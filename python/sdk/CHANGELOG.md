# Changelog

The changes to the Xynolog SDK for Python, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Representation`, the model needs its `checksum`, where it could be None.
- **Breaking:** `ARCHIVIST_LAYOUT` states every kind of file there is in a
  knowledge base's folder, as `files`: where it is, how it is written, the
  schema it keeps to, and who writes it (protocol#343). Its project file and
  the files that had a table of their own, `chosen_files`, are among them. A
  log's place is its `directory`, where it was its `path`, and
  `stack_directory` is where the stack's documents are. What the Archivist
  makes again from the record is a table of its own, `ARCHIVIST_DERIVED`.
- **Breaking:** of the functions that fill a text,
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
  rules (protocol#351). `STEWARD_RULES` has `definitions`: each word that is
  defined, and each way for it to be so. `STEWARD_WORDS` has `facts`, the words
  that need code of their own, where it had `predicates`. A part of a rule is a
  `StewardRulePart`, whose word is any there is.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `may_still_run` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun. A request of an exclusive `ControlMethod`
  waits for its turn, and holds the other exclusive requests off while it has
  it. One that has given its turn up goes on beside the next.

## 0.8.5

### Added

- `xynolog.types.ResourceOrigin` and `OriginLearned` (Protocol c307272,
  protocol#267): the address a resource came from, an absolute URI, and how
  that address was learned: `given`, `read` or `stated`. An upload states one
  as `PutBinaryRequest`'s `originated_from`, and its form carries it as JSON
  text, in one field, `originatedFrom`. An upload that states none sends no
  such field. `YieldCreateCommand` and `ResourceCreatedPayload` have the member
  too.
- The sdk conformance driver's `put` takes `originatedFrom`, a
  `ResourceOrigin`, for Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `client.job.create(job, asked_of)` asks for a job, a
  `xynolog.types.JobDescription`, and answers with the job, which its caller
  need not follow. `client.job.take(job, instrument)` takes one that waits, and
  `client.job.complete(job, result, instrument)` and `client.job.release(job,
  completed_units=…, unit_cursors=…, instrument=…)` end the attempt of whoever
  holds it. Each is answered with whether it was `accepted` and the `job` as it
  stands, so somebody who comes too late is told who has it, and nothing is
  raised.
- `client.job.workers()`: the accounts whose programs take jobs, and what each
  of their workers accepts. `client.browse.profiles(dids)`: everybody a
  knowledge base knows by name, or those of some DIDs, for whoever is to ask
  somebody by name.
- `client.mark.delegate`, `client.yield_.delegate` and
  `client.yield_.delegate_anchored_text` take `asked_of`, whom the job is asked
  of. Without it, it is asked of anybody.
- `xynolog.claims.Worker`: one of the things a program runs that take jobs, with
  the id it was made with, what it `accepts`, and its `engine` and `limits`
  where it has them. A program makes each once, when it starts, and gives it to
  `client.job.claim` of whatever client it has. So the job in hand, and an end
  that was not answered, outlive a client that is replaced. A client tells the
  queue which workers it runs before any of them claims, and again when that
  changes, and ends what a killed run of the program left (protocol#328).
- A held job is given back with `release`, with the units it reached: it waits
  for somebody again, and no try is spent (protocol#328).
- What was made for a job, by the record and by nobody's word: the `made` of a
  `xynolog.types.Job` that ended, a `JobMade`, which counts the annotations or
  names the resource or the text (protocol#328).
- `xynolog.job_description.job_description`: what a job asks for, read from the
  job (protocol#328).
- A resource's scope carries the recorded cancellation of a job,
  `job:cancelled`, a `JobCancelledPayload` (protocol#273), and that a job was
  given back, `job:released`, a `JobReleasedPayload` (protocol#328).
- `xynolog.state.JobsStateUnit`: every job of a knowledge base, or of one of
  its resources, as one `JobsState` a program reads and watches: this client's
  own and everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each
  change as the dispatcher announces it.
- `client.job.list`: one page of the jobs a knowledge base's queue has, or of
  one resource's, oldest first, the ended among them (protocol#274 and
  protocol#290), a `JobListResponse`. Its `JobListRequest` states a `limit`,
  1 to 200, and the place the page begins `after`: the `next` of the page
  before. A page with no `next` is the last.
- `client.job.announce`: every `job:announce`, a `JobAnnouncement`: a job as
  the queue has it after a change, or the id of one the queue has let go of
  (protocol#290).
- A job's `metadata` has a `revision`, which each change of the job raises, and
  the `params` of a job of one annotation name it, as `annotation_id`
  (protocol#290).
- Who asked for a stop, and when: `cancel_requested` of a `JobRunning` and of a
  job that ended after it was asked for, a `xynolog.types.JobStopRequested`
  (protocol#273, protocol#276 and protocol#328).
- `xynolog.types.SpecificResource` has a `selector`: the passage of its source
  it names, as a generation's citation states it (protocol#271).
- `xynolog.service_tables.WORKER_GENERATION_CHOICES`: the tasks and the
  structures a generation can be asked for, each with the label a client offers
  it by (protocol#272).
- A resource can hold several files (protocol#277). A `PutBinaryRequest` takes
  `representations`, a resource's further files, each a
  `xynolog.types.PutRepresentationRequest`: they are sent in the upload's one
  request, and its size and its progress are of all its files together.
- `client.yield_.representation`, and `put_representation` of a
  `ContentTransport`: a file added to a resource that is there. It is an
  `Upload`, which reports its progress and is awaited for an
  `AddRepresentationResponse`, the representation that holds the file's bytes,
  as the resource now has it.
- `client.browse.resource_representation` and `resource_representation_stream`,
  and `get_binary` and `get_binary_stream` of a `ContentTransport`, take a
  `checksum`, and read the file of the resource that has it. Without one they
  read the display. A gateway from before protocol#277 answers a read by
  `checksum` with the display's bytes.
- The media type `application/vnd.apple.drawing`, which a knowledge base
  stores.
- `xynolog.testing.PutRepresentation`: what an `InMemoryContent` records of a
  call of `put_representation`.
- The sdk conformance driver's `put` and `upload` take `representations`, an
  upload's further files, for Protocol's
  `sdk/wire/content-upload-representations`.
- `xynolog.types.ServiceStatus` has a `container`, a `ServiceContainer`: the
  container a service runs in, by its name, the image it was started from, the
  most memory it may use and when it was started (protocol#281).
- `xynolog.service_texts` gains a function for each answer the Archivist gives a
  file added to a resource, such as
  `archivist_messages_http_representation_place_taken`, and for its refusal of
  new content sent to another place than the display's (protocol#277).
- `xynolog.types.Instrument` (protocol#279): one thing an act was done with,
  such as a model, a text extractor, an application or a pen. It has a `name`,
  and may have a `provider`, a `version` and `settings`: numbers, texts, and
  true or false, under names of the writer's choosing. It is the caller's own
  word, which the knowledge base records beside who acted, and never checks. An
  `Annotation`, a `ResourceDescriptor` and a `Representation` have the
  `instrument` of the act that made them, and a `StoredEventResponse` its own.
- The calls that record something take an `instrument`, last and optional:
  `client.frame.add_entity_type`, `add_entity_types` and `add_tag_schema`;
  `client.mark.annotation`, `delete`, `archive`, `unarchive` and
  `update_entity_types`; `client.bind.body`; and a held job's `commit`,
  `complete`, `fail` and `release`. An upload states one as `PutBinaryRequest`'s
  `instrument`, each further file its own as `PutRepresentationRequest`'s, and
  a clone as `CreateFromTokenOptions`'. Each call says its own, and none is
  kept for the next. An end the SDK says of itself carries none.
- The sdk conformance driver's `put` and `upload` take an `instrument`, and so
  does each of their `representations`. The worker conformance driver's
  `commit`, `complete`, `fail` and `release` take one.
- `PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind of
  id of its own, among `xynolog.identifiers`.
- `ArchivistStreamName` (protocol#296): what a log of a knowledge base's record
  is called: `resources/` and a resource's id, `vocabulary`, or `principals/`
  and the DID of a person or an agent. The Archivist's routes gain those that
  read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `xynolog.service_texts` gains a function for the Archivist's refusal to start
  over an event file that is in no log,
  `archivist_messages_boot_misplaced_events`, and those for what its two new
  routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `ConformanceStepBackendBackend` gains `"added"`.
- `xynolog.service_texts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `archivist_messages_logged_directory_not_flushed_fields_directory`
  (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `client.yield_.message` uploads one as a turn,
  `client.yield_.turn` makes a resource the knowledge base has a turn, and
  `client.mark.name_conversation` names the conversation. Their ids are kinds
  of their own among `xynolog.identifiers`, `ConversationId`, `TurnId`, `RunId`
  and `CallId`, and the caller makes them.
- `client.conversation`: what is recorded of a model run over a conversation
  (protocol#303). `start_run` says what the model is given and shown,
  `call_tools` each tool it calls, with its arguments, a
  `xynolog.types.ToolArguments` of any JSON, `return_tool` what came of one,
  and `end_run` that the run ended with no answer. `client.yield_.given_text`
  keeps a text a model is given, its instructions or the definitions of its
  tools: the same text is one resource.
- `client.browse.conversations`, `client.browse.conversation` and
  `client.browse.conversation_run`: live queries of the conversations a
  knowledge base has, of one, as a `xynolog.types.Conversation`, and of one run
  over it, as a `xynolog.types.ConversationRunDetail` (protocol#303). They are
  asked again when a turn is added, a conversation is named, and a run starts
  or ends.
- `xynolog.types.ResourceDescriptor` and `ResourceCreatedPayload` have
  `made_as`, which says that a resource was made as a `message`, as
  `instructions` or as `tool-definitions`, and `client.browse.resources` takes
  `made_for_conversation`, which admits those alone, or none of them
  (protocol#303).
- `xynolog.http.gateway_http.GatewayRoute` says whether an operation takes an
  `Idempotency-Key`, as `keyed`, and `GIVEN_TEXT_FORMATS` there is the media
  type of each text a model is given.
- `xynolog.testing.InMemoryContent` keeps a message and a given text as
  resources, and gives a conversation and a run as `seed_conversation` and
  `seed_conversation_run` stored them. `PutMessage`, `PutGivenText`,
  `GetConversation` and `GetConversationRun` are what it records of a call.
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `xynolog.channels.CHANNEL_FACTS`: every channel, by its name and in the order
  of the bus registry's event map, with its `ChannelFacts`. A channel's facts
  are what its payload is (`shape`, a `ChannelShape`), the schema a payload
  emitted on it is validated against (`validate`), its `kind`, `audience` and
  `effect`, whether it never crosses the wire (`in_process`), who may emit it
  (`may_emit`, a `MayEmit`), whether its emitter may say what they did it with
  (`instrument`), how it is delivered (`delivery`), and the stamps its payload's
  schema declares (`stamps`). An event of the record's `shape`, a
  `StoredEventShape`, gives its `RecordStream`: what the stream it is in is of
  (`kind`), and the member of the event that says which one (`named_by`).
- `xynolog.channels.MARK_COMMIT`, `WEAVE_APPLIED` and `BUS_RESUME_GAP` say what
  the bus registry says of them.
- `client.yield_.anchored_text(resource_id, data)`, and the content transport's
  `put_anchored_text`: the text of a file whose bytes are not its text, such as
  a PDF, with the place of each word, added as one of its resource's files
  (protocol#307). A `PutAnchoredTextRequest` says which bytes it was read from,
  as `content_checksum`, and, where those have a text already, which one it
  `replaces`. A `Representation` has a `content_checksum`, which says of an
  anchored text what it was read from.
- `client.yield_.delegate_anchored_text(resource_id, params, asked_of)`: asks a
  worker to read a file for its text, and follows the job (protocol#308). Its
  result, an `AnchoredTextJobDone`, says what became of the text.
- `xynolog.anchored_text.unpack_anchored_text`: the text and the place of each
  word that such a file holds, or the decline that says why there is none.
- `xynolog.anchored_text.text_under`: the text under a rectangle on a page, for
  the quote of an annotation drawn there. It refuses a text with an item outside
  it, as `annotation_of_span` does.
- `xynolog.annotations.pdf_fragment` and `xynolog.annotations.pdf_rectangle`: the
  `FragmentSelector` that holds a rectangle on a page of a PDF, and the rectangle
  one holds, or `None` (protocol#329). A rectangle that no reader would find is
  refused with a `ValueError`.
- `xynolog.testing.InMemoryContent` takes an anchored text, records a
  `PutAnchoredText`, and refuses one as a knowledge base does. Its
  `representations` gives what a resource holds, for a test to answer the
  resource's description with. Its `seed_anchored_text` says what a read of the
  resource's anchored text gives.
- `job:ask`, by which a service has the queue hold a job that a rule asks for,
  and `xynolog.types.JobRule`, the rule: a job's `metadata` and the events of
  its attempts name it where nobody asked for the job (protocol#311).
  `xynolog.service_tables` gains what the service that asks goes by:
  `STEWARD_FOLLOWED`, `STEWARD_RULES` and `STEWARD_WORDS`.
- `xynolog.service_texts` gains a function for each refusal of an anchored text,
  such as `archivist_messages_http_representation_text_replaced`, and for what a
  worker says of a file it reads.
- A `MediaType` of `xynolog.media_types_table` says how an annotation is anchored
  in it, its `anchoring` (protocol#307).
- `xynolog.timing.READER_TIMEOUT_MS`, how long what reads a file for a worker
  may take over one page, and `MAX_GENERATED_BYTES_COUNT`, how large a file a
  worker makes may be (protocol#308).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods in
  `xynolog.control_methods`, for the workers of a machine (protocol#295).
  `WORKERS_LIST`, `WORKERS_ADD`, `WORKERS_REMOVE`, `WORKERS_GIVE` and
  `WORKERS_WITHDRAW` are for the workers this machine runs: each is a
  `MachineWorker`, which can be added, removed, and switched on or off for one
  knowledge base. `IDENTITY_WORKERS_LIST`, `IDENTITY_WORKERS_GRANT` and
  `IDENTITY_WORKERS_REVOKE` are for the workers that other people run and one
  knowledge base lets in, each an `IdentityWorker`.
- `StackStartParams`, `StackStopParams` and `LogsFollowParams` take a `worker`,
  the name of the one worker that is meant. `ServiceStatus` and `LogRecord`
  have it too, for a worker's row and a worker's line (protocol#295).
- `WorkerPool` states the `workers` a machine provides beside those of its
  knowledge bases, each with the engine of each kind of job, as `JobEngines`
  has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `xynolog.types.RepresentationNotAcceptable`: a 406's body, which says why a
  resource has nothing of the media type asked for (protocol#339).

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`. `ARCHIVIST_LAYOUT`
  names it, as `folder`, and says where its project file and its stack's
  documents are, as `project_file` and `stack`.
  `archivist_layout_stack_inference` gives the place of an Inference document by
  its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `archivist_layout_streams_resource_path` and
  `archivist_layout_chosen_files_anchored_text_path` give the paths.
- **Breaking:** the module `xynolog.protocol_data` is gone from the
  distribution: only tests read Protocol's printed tree. The tests of Xynolog's
  own repositories read it through `xynolog-protocol-data`, imported as
  `xynolog_protocol_data`, a distribution that is only in the SDK's artifact
  bundle and that PyPI does not hold. The types of the tables the SDK carries
  stay.
- **Breaking:** the `rel` of a `Representation` says what it is for, and only
  that (protocol#277): `display`, `source`, `thumbnail`, `preview`, `optimized`,
  `anchored-text` or `other`. `original` and `derived` are gone. An SDK of this
  version refuses a resource whose representation a service still calls
  `original`, and an SDK of 0.8.4 or earlier refuses every resource whose
  display says `display`: services and clients move together.
- **Breaking:** the `memory` of a stack document's `ResourcesLimits` is a
  `MemoryLimit`, a type of its own over `str`, where it was a `str`
  (protocol#281).
- **Breaking:** `xynolog.resources.primary_representation` gives the
  representation whose `rel` is `display`, wherever it is listed, and `None`
  when a resource has none. It gave the first. `primary_media_type` reads the
  same one.
- **Breaking:** a `ContentTransport` has a further method to implement,
  `put_representation`, and its `get_binary` and `get_binary_stream` take a
  `checksum`, `None` when the display is asked for.
- **Breaking:** an `Upload` is generic in what it is awaited for: `put_binary`
  and `client.yield_.resource` give an `Upload[CreateResourceResponse]`. Who
  makes one also gives it what reads the resource's id from that answer.
- **Breaking:** the records of an `InMemoryContent` say more: a `PutBinary` has
  the bytes of its `representations`, and a `GetBinary` and a `GetBinaryStream`
  the `checksum` they were given.
- **Breaking:** Protocol c307272 (protocol#267): the `originated_from` of a
  `ResourceDescriptor` and of a `ScoredResource` is a `ResourceOrigin`, where
  it was a `str` that no released service wrote. A reader built on an SDK of
  0.8.4 or earlier refuses a reply that holds one.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `client.job.status` gives a `xynolog.types.Job`, where it gave a
  `JobStatusResponse`, which is gone, and `JobStatusResponseStatus` with it. A
  `Job` is the member of its state, `JobPending`, `JobRunning`, `JobComplete`,
  `JobFailed` or `JobCancelled`, which a `match` tells apart. Its id, type,
  requester and creation time are in its `metadata`, and its `params` are there
  too. `result` is on a `JobComplete` alone, `None` when the job completed
  without one, and `error` and `failure_class` are on a `JobFailed` alone. A
  dispatcher that answers the old shape is refused: a follower that asks one
  for a job's status ends with a `TransportError` coded `error`.
- **Breaking:** a `YieldJobDone` states its `citations`, those made, and its
  `citations_dropped`, those the model wrote that were not (protocol#271). A
  worker that completes a `yield` job states both, and a completion without
  them is refused.
- `client.browse.resource`, `client.browse.resources` and
  `client.match.resources` ask again when a representation is added to a
  resource or removed from it.
- **Breaking:** a `Delegation` gives the job itself (protocol#328): read, a
  `xynolog.types.Job` each time the queue has changed it, as it was asked for
  first, and awaited, the `JobComplete`. It gave a `JobEvent` for each frame a
  worker sent, and is a `Delegation` of nothing, where it was one of its verb's
  completion. A job that waits again after a failure is given as that, with its
  `last_attempt`, and a job that failed or was cancelled is given before the
  follower raises it. A follower gives up on no job by itself: whoever has it may
  be a person. So `client.yield_.delegate` takes no stall deadline.
- **Breaking:** `client.job.claim(worker)` takes a `xynolog.claims.Worker`, and
  each wait of the claiming by its name (`job_claim_timeout_ms`,
  `held_job_stall_ms`, `held_job_stall_check_ms`, `mark_commit_timeout_ms` and
  `mark_commit_again_ms`). It took a `ClaimOptions` that said what the worker
  accepts (protocol#328).
- **Breaking:** a held job has no `start`: claiming it is what starts it. Its
  `complete` and `fail` return a `xynolog.types.JobReply` once the queue has
  answered, and say the end again until it does, where they returned once it was
  sent. A held job has no `cancel`: asked to stop, it says `release`. Its
  `annotation_id` is gone, and `cancelled` turns true as well when the attempt is
  over at the queue (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** `client.job.cancel`, which takes an `instrument`, answers with a
  `JobReply` (protocol#328).
- **Breaking:** a `MarkJobDone` states what was `found` and not what was
  `persisted`, and a `YieldJobDone` names no resource: the job's `made` says what
  the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and `instrument` is what the holder says of the end alone. The command
  that creates an annotation, and an upload made for a job, name the `attempt`
  beside the `job_id` (protocol#328).
- **Breaking:** `client.mark.annotation` takes a `MarkAnnotationRequest`, which
  has what a `CreateAnnotationRequest` has, and the `job_id` and the `attempt` of
  the job the annotation is for, where it is for one (protocol#332).
- **Breaking:** a `MarkStateUnit` and a `YieldStateUnit` hold the `job` as it
  stands, which `dismiss_job` lets go of, and the `failure` it ended with, in
  place of its id, its progress and its outcome, and `request_delegate` and
  `generate` take `asked_of` (protocol#328).
- **Breaking:** `xynolog.error_codes.BusRequestErrorCode` has
  `bus.not-registered`, of a claim by a worker the queue was not told of, in
  place of `bus.unauthorized` (protocol#328).
- **Breaking:** an `EngineEntry` and an `EngineWithLimits` have no `jobs`:
  `client.job.workers()` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** a held job sends a batch again when the record does not answer
  for it (protocol#302). `job.commit` does so for up to twice
  `mark_commit_timeout_ms`, two minutes unless a worker states another, where
  it asked the record whether the batch's last annotation was there. An answer
  that cannot be read is no longer a yes: after a `mark:commit-ok` that is not
  its channel's the batch is sent again, once. `complete`, `fail`, `release` and
  the claims' `aclose` end a commit that waits for the record, which fails as
  `bus.closed`, where it went on waiting. The batch is taken when `job.commit`
  is called, not when it is first awaited. `client.job.claim` is told how long a
  commit waits to send its batch again after any failure but a timeout, which is
  followed at once, as `mark_commit_again_ms`.
  `xynolog.types.DurabilityEvidence` is gone, and the `durability` of a
  completion and of a failure with it. `JOB_COMMIT_CHANNELS` names the replies
  of `mark:commit` alone: a worker that asks for an annotation names
  `browse:annotation-requested`'s itself.
- An upload with a text UTF-8 cannot write, such as half of a surrogate pair,
  fails with a `TransportError` coded `error`, which the transport reports as
  it does any other. It failed with a `UnicodeEncodeError`, and unreported.
- An upload of a file whose `format` holds a line break fails with a
  `TransportError` coded `error` before it begins. The rest of the format was
  sent as a header of the file's part.
- Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`, which
  `types.SupportedMediaType` gains.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `MarkArchiveCommand` has no `storage_uri` and no `keep_file`,
  and `MarkUnarchiveCommand` has no `storage_uri`. `mark.archive` and
  `mark.unarchive` never sent one. The service text
  `archivist_messages_refusals_unarchive_without_file` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `yield_.resource` and `yield_.create_from_token` fail for such a place, and a
  generation that names one fails once its content is made.
  `xynolog.service_texts` gains the words of the refusal,
  `archivist_messages_refusals_storage_uri_hidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `xynolog.http.gateway_http` names its headers: `REQUEST_HEADER_RANGE`,
  `REQUEST_HEADER_IF_RANGE`, `RESPONSE_HEADER_ACCEPT_RANGES`,
  `RESPONSE_HEADER_CONTENT_LENGTH` and `RESPONSE_HEADER_CONTENT_RANGE`.
  `xynolog.service_texts` gains the words of the refusal,
  `archivist_messages_http_content_range_not_satisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `annotation_of_span` and `annotation_of_resource` take no
  `generator`, and `PutBinaryRequest` and `YieldCreateCommand` have none. An
  annotation that states a `creator`, a `generator`, a `was_attributed_to` or
  an `instrument` of its own is refused. What a generator's `provider`, `model`
  and `parameters` said, an `Instrument` says in its `provider`, `name` and
  `settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `AgentSoftware` has no `provider`, `model` or `parameters`, and `AgentPerson`
  no `nickname`, `email`, `email_sha1` or `homepage`. `AgentOrganization` is
  gone. An agent's `id` is required. The `generator` of an `Annotation`, a
  `ResourceDescriptor` and a `ResourceCreatedPayload` is one agent, never a
  list, and a `ResourceClonedPayload` has one; both payloads always state
  `generator`, `creator` and `was_attributed_to`. This SDK refuses an agent
  that has any other member, as a log written by an earlier release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: each one's `may_emit` in `xynolog.channels.CHANNEL_FACTS` is
  `NobodyMayEmit()`, and the gateway refuses an emit of one. A worker's account
  needs no role.
- Of the refusals in `xynolog.service_texts`,
  `archivist_messages_refusals_annotation_with_provenance` takes the place of
  `archivist_messages_refusals_annotation_with_creator`,
  `archivist_messages_refusals_executor_not_software`,
  `archivist_messages_refusals_generator_not_executor`,
  `archivist_messages_refusals_multi_agent_annotation` and
  `archivist_messages_refusals_multi_agent_create`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` requires a `storage_uri`, and
  `yield_.create_from_token` sends it as it is given. The SDK made the place
  from the clone's title, at the root of the working tree, so two clones with
  one title shared a file, and a title with no letter a to z and no digit
  failed. `xynolog.media_types.storage_uri`, which made it, is gone.
  `storage_file_name` still makes a file name from a title, for a program that
  proposes a place.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave `None`. `frame.add_entity_type` gives `True` for a
  type the knowledge base did not have, and `frame.add_tag_schema` for a schema
  that is new or differs from the one under its id; each gives `False` where
  there was nothing to change. `frame.add_entity_types` gives the types that
  were new, in the order they were given. An Archivist that does not say is
  refused.
- **Breaking:** an add that changes nothing is not recorded, and
  `frame:entity-type-added` or `frame:tag-schema-added` does not follow it
  (protocol#296). Go by what the call gives, and do not wait for the event.
- **Breaking:** the record has a log for each resource, one for the vocabulary,
  and one for each person and agent, where the last two shared one under
  `__system__` (protocol#296). `ArchivistLayoutStreams` takes the place of
  `ArchivistLayoutEventStream` and `ArchivistLayoutSystemStream`,
  `ArchivistLayoutProjections` that of `ArchivistLayoutSystemProjections`, and
  `ArchivistLayoutStreamsResourceTree` that of
  `ArchivistLayoutEventStreamTree`. An `ArchivistStream` has the `name` of its
  log, where it had a `resource_id`. `SmelterApplied` and `WeaverFolded` state
  which kinds of log each service follows, as `follows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `xynolog.service_texts`,
  `archivist_layout_streams_resource_path` takes the place of
  `archivist_layout_event_stream_path`,
  `archivist_messages_http_resource_events_bad_request` that of
  `archivist_messages_http_events_bad_request`, and
  `archivist_messages_http_resource_events_read_failed` that of
  `archivist_messages_http_event_read_failed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `yield_.resource` and `yield_.create_from_token` fail as `conflict` for a
  place where a file of other bytes is, or where a resource has one, though it
  be archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `xynolog.service_texts` gains the words of the refusals,
  `archivist_messages_refusals_storage_uri_taken`,
  `archivist_messages_http_upload_place_empty` and
  `archivist_messages_http_representation_place_empty`.
- `xynolog.testing.InMemoryContent` replaces no file either: bytes a resource
  does not hold yet, sent to a `storage_uri` where a file is already, fail as
  `conflict`, as they do at a gateway, and nothing of that upload is stored. A
  test that uploads twice gives each upload a `storage_uri` of its own.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `referenced_by` of a
  `xynolog.types.GetReferencedByResponse` is of `IncomingReference`s, each an
  `AnnotationReference`, which takes the place of
  `GetReferencedByResponseReferencedByItem`, or a `ConversationReference`. Each
  says which it is by its `kind`, and a reply whose references have none is
  refused.
- **Breaking:** a `ContentTransport` has further methods to implement:
  `put_message`, `put_given_text`, `get_conversation` and
  `get_conversation_run`. A `match` that lists every
  `xynolog.refresh.CacheQuery` or every `xynolog.testing.ContentCall` states
  the new ones.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential.
- **Breaking:** an address opens one file of a resource (protocol#314).
  `client.auth.media_url` takes the place of `client.auth.media_token`, and the
  `get_media_url` of `GatewayOperations` that of `get_media_token`. Each takes
  the `checksum` of the file beside the resource, and gives a
  `xynolog.types.MediaUrl`: a `url` for what is given an address and nothing
  else, such as an image, a media player or a download link, which opens that
  file for as long as `expires_in_seconds` says, counted from when it was asked
  for. They gave a token that opened every file of the resource, and did not say
  for how long. A class of a caller's own that implements `GatewayOperations`
  must follow. `xynolog.types.MediaTokenRequest` and `GatewayMediaTokenClaims`
  require a `checksum`, the claims' a `GatewayMediaTokenClaimsChecksum`, and
  `MediaTokenResponse` an `expires_in_seconds`. It needs a gateway of the same
  Protocol: the answer of an earlier one does not say how long its token is good
  for, and is refused.
- **Breaking:** `xynolog.testing.StubGateway` is told what `get_media_url`
  answers by its `media_url`, which takes the place of `media_token`, and its
  `calls` name the checksum after the resource, as
  `get_media_url res-1 <checksum>`.
- The sdk conformance driver takes `media-url`, a resource and a `checksum`, in
  place of `media-token`, for Protocol's `sdk/wire/media-url`.
  `ConformanceStepBackendBackend` gains `"address-opened"` (protocol#314).
- `xynolog.service_texts` gains a function for the checksum a media token
  states, `gateway_media_token_claims_checksum`, and
  `xynolog.http.gateway_http` names the query parameter the token goes in,
  `QUERY_MEDIA_TOKEN` (protocol#314). `xynolog.http.content` gains `path_of`,
  a route's path with the ids it names in place.
- `client.mark.delegate` and `client.yield_.delegate` are told how their job
  goes, by `job:announce`, and ask for its status on no timer (protocol#309).
  They ask only where they may have missed something: the stream opened again
  after a drop, an announcement was refused, or the queue let go of the job. An
  ask that failed and may yet be answered is made again after `job_ask_again_ms`.
- **Breaking:** a `JobError` always has the `job_id` of its job, where that of a
  job that stalled could be `None` (protocol#309).
- **Breaking:** the `job_status_poll_ms` of `ClientTiming` is
  `job_ask_again_ms`, and how long `JobsStateUnit` waits to list again after a
  failure that may pass, as before (protocol#309).
- **Breaking:** `xynolog.channels.CHANNEL_FACTS` takes the place of
  `xynolog.channels.CHANNEL_SCHEMAS`, which gave a channel's `validate`.
- **Breaking:** a channel has no `stamps`: its facts' `stamps` are the same. A
  channel is read by the stamps of its name, so one made for a name the bus
  registry does not have cannot be read.
- **Breaking:** an `xynolog.channel.Operation` is given its `reply_names`, as it
  is its `failure_names`.
- `xynolog.channels.BRIDGED_CHANNELS` and `RESOURCE_SCOPED_CHANNELS` name the
  channels they did, in the order of the bus registry's event map.
- **Breaking:** `client.browse.resource_anchored_text` reads the text from the
  resource's files, and never waits (protocol#307). It is one request, for the
  resource with `Accept: application/vnd.xynolog.anchored-text+json`, and the
  knowledge base chooses the text that was read from the display's present bytes
  (protocol#339). An answer is never `unknown`: a resource nobody has is a
  request that fails.
- `client.browse.resource_graph` asks for the resource with
  `Accept: application/ld+json` (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `HeldYieldJob`'s `description` and the `params` of a
  `YieldJobDescription` are each a `GenerationJobParams` or an
  `AnchoredTextJobParams`, and a `yield` job's result may be an
  `AnchoredTextJobDone`. A `GenerationJobParams` states `yields`, which is
  `"resource"`, and is refused without it.
- **Breaking:** a filter of `yield` jobs has `params`, which say what the jobs
  it admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `engine` of a `WorkerEngineHealth` may be absent: a worker's
  engine that reads files for their text has no model. A `WorkerEngineConfig` is
  one of the two (protocol#308).
- **Breaking:** the text source of a media type whose text has to be read out of
  its bytes is `derived`, where it was `pdf-text-layer` (protocol#307), and the
  anchored text's own type, `application/vnd.xynolog.anchored-text+json`, is a
  `SupportedMediaType`.
- **Breaking:** an `ExtractionMethod` may be `transcribed`, a text somebody wrote
  out, and is no longer `text-passthrough` (protocol#307).
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `no-last-event-id`. The client asks once more for what it holds of the
  resource, and resumes from there afterwards. It learns the same way of what
  was recorded while its stream was down, or while nobody observed the
  resource, where nothing had come on the scope before. That gap carries no
  `lastEventId`, so `last_seen_id` of a `types.BusResumeGap` is `None` there.
  `metadata`, a `types.BusResumeGapMetadata`, is new, and its
  `sequence_number` is the last event the gap stands for.
- A resource's name has at least one character and at most 1,024
  (protocol#338): the `name` of a `types.PutBinaryRequest` and of a
  `types.CreateFromTokenOptions`, and the `title` of a
  `types.GenerationJobRequest`, which the document a job writes is called by.
  What an act was done with is bounded too: at most 16 of `types.Instrument`,
  each with at most 64 `settings`, whose names have at most 64 characters, and
  at most 256 characters in its `name`, its `provider`, its `version` and each
  text among its settings. The `model` of a `types.Engine` has at most 256 too.
  A knowledge base refuses what is longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `types.ExtractionDeclinedReason`, `types.JobDeclinedReason` and
  `types.SmeltSettledReason` gain `"language-not-taken"`. An SDK of 0.8.4 or
  earlier refuses a reply that says so.

### Removed

- **Breaking:** `client.job.poll_until_complete`,
  `xynolog.types.JobPollOptions`, `xynolog.timing.JOB_POLL_MS`,
  `xynolog.timing.JOB_POLL_TIMEOUT_MS` and the `job_silence_ms` of
  `ClientTiming` (protocol#309). `client.mark.delegate` and
  `client.yield_.delegate` give a job's end when it comes, and `JobsStateUnit`
  each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `client.job.queued`, `client.job.progress`,
  `client.job.complete` as a stream and `client.job.fail`, with
  `xynolog.types.JobEvent`, `JobCompleteCommand` and `JobFailCommand`;
  `job.stalled`, of `xynolog.error_codes.JobErrorCode`; the stall deadline of a
  generation, `xynolog.namespaces.yield_.generation_stall_deadline_ms`, with
  `xynolog.timing.GENERATION_STALL_FLOOR_MS`, `GENERATION_STALL_PER_TOKEN_MS` and
  `GENERATION_STALL_ASSUMED_TOKENS_COUNT`; `mark:delegate-timeout` and
  `xynolog.timing.DELEGATE_SILENCE_MS`; and `xynolog.claims.will_retry_after`,
  for the dispatcher alone decides whether a job is tried again.
  `client.job.announce()` gives each job as it stands.
- **Breaking:** `xynolog.discovery` and `xynolog.http.discovery`
  (protocol#317). They read the document a launcher wrote of the knowledge
  bases it manages, for Xynolog's web app, and both are gone. The document's
  types leave `xynolog.types` with them: `DiscoveryDocument`, `DiscoveryState`,
  `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so do
  `ClientDiscoveryAbsent`, the table of those reasons, and
  `xynolog.timing.DISCOVERY_INTERVAL_MS`. What a launcher manages is its
  control API's to say, in a `xynolog.types.KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317), of
  `xynolog.types.ServiceRole` and of a `SettingsPathParams`' `document`, and
  its stack document's types, `Browser` and `BrowserSpec`. A launcher released
  before this still names the role in its status, so a program that reads one
  moves with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): `GET_RESOURCE_JSON_LD`,
  `GET_RESOURCE_JSON_LD_ANSWERS` and `RESPONSE_HEADER_LINK` of
  `xynolog.http.gateway_http`, `GET_RESOURCE_JSON_LD` of `archivist_http`, and
  `archivist_messages_http_jsonld_not_found` of `service_texts`. A resource's
  own address gives its description to who asks for `application/ld+json`, by
  `GET_RESOURCE_REPRESENTATION_AS_LD_JSON`.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five;
  `xynolog.types.AnchoredTextEntry` and the other types of an
  entry, its stamp and its write; the reason `unknown` for a text's absence;
  `xynolog.timing.ANCHORED_TEXT_REASK_MS` and `GENERATED_TEXT_ASKS_COUNT`; the
  channels `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfs_at_once` and
  `anchored_text_dir` of the services' settings; the functions of
  `xynolog.service_texts` for what is gone; and the span
  `content.get_anchored_text`.

## 0.8.4

### Added

- `xynolog.protocol_data`: Protocol's printed tree, read into this package's
  types, for a test that lays the tree and names its root. A function for each
  table reads it as its type: the one `xynolog.types` declares of the table's
  schema, else one the module declares of the table's model (`RetryCasesTable`
  for `retry/cases.json`). `schema` reads a schema by its `$id`, `openapi` and
  `archivist_openapi` each OpenAPI document, bundled, and `sdk_suite` and
  `worker_suite` each case of the conformance corpus by its name. It is
  generated from the catalog of Protocol's tree, and lists every table's
  function (`TABLES`), every schema's `$id` and each suite's cases. A program
  that runs reads none of it. This package's tests read the tree through it
  alone.
- `xynolog.knowledge_graph_views.derive_views`: the views of a knowledge
  graph's main resource, read off the graph: its connections, the resources
  that cite it (`cited_by`, `cited_by_count`) and the entity types of the other
  annotations on it (`sibling_entity_types`), as the generated
  `xynolog.types.KnowledgeGraphViews`, of `GraphConnection`s and
  `GraphCiter`s. Each one's `resource_id` is a `ResourceId`, so it raises
  `InvalidIdentifier` on a citer or a connection's target that is no
  resource's id. Protocol's `librarian/derive-views-cases.json` holds it.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- `telemetry.in_trace(trace)`: be in `trace`, in the span current where it
  is entered when that span is of `trace`, and continuing `trace` otherwise.
  It is what a held job sends each of its messages in.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `xynolog.types.ConformanceHeldJob`, with its `description` of either verb:
  the job a worker driver's claimed line reports (protocol#184), every member of
  `HeldJobRecord` and the held job's `description`.

### Changed

- **Breaking:** Protocol 330d400 (protocol#263): a knowledge base's DID has one
  spelling, and `xynolog.identifiers.KbDid` refuses every other. A part of its
  domain is ASCII letters, digits, `.`, `-` and `_`, written as themselves, and
  any other character percent-encoded in upper case, but for `~`, which it
  never holds; and none is empty, `.` or `..`. So `did:web:localhost%3a4000`,
  `did:web:example.org:%72esearch` and `did:web:bücher.example`, which it took,
  it refuses. The `domain` a project file states, `roots init` is given and a
  knowledge base's identity holds is held to the same rule.
- **Breaking:** Protocol 870ead1 (protocol#196): a knowledge base's DID is a
  kind of id. `xynolog.identity.kb_did` returns a `KbDid`, the type
  `LibrarianHealth`, `SmelterHealth` and `WeaverHealth` take for `kb`, where it
  returned a `UserId`. `KbDid` is an `Identifier` of `xynolog.identifiers`, whose
  constructor raises `InvalidIdentifier` for text that is not `did:web:` and a
  domain, where it was a `NewType` of `str`. `ConnectionIdentity.did` is a
  `KbDid`. At Protocol d4dc079 (protocol#198), so are `NewKnowledgeBase.did`,
  `KnowledgeBase.did`, `Expected.did`, `DiscoveredKB.did`, the `did` of
  `CodespaceRoot`, `LocalRoot` and `KnowledgeBaseStatus`, `expected_did` in
  `BeginAuthorizationOptions`, `SignedIn` and `PendingAuthorization`,
  `KbReadVerdictConflict.observed_did`, and `KbIdentityConflict.expected_did`
  and `observed_did`, where each was a `str`.
- Protocol 73edfc4 (protocol#176 to protocol#179, and protocol#181):
  Protocol is written as OCaml values in `definitions/`, and the generator
  reads that model, not Protocol's files. The schema texts, the MCP tools' schemas and the carried
  tables are the JSON Protocol's printer writes: the same values, with each
  object's members in the printer's order, and the descriptions as Protocol
  now words them. The names of the sign-in store's files and the byte a
  Windows writer locks come from Protocol's `sign-in-store/names.json` table,
  with its docs, and no longer from the store's README. Nothing the SDK does
  changes.
- `ConformanceDriverLineClaimed`'s `claimed` is now
  `xynolog.types.ConformanceHeldJob`, not `HeldJobRecord`: a worker driver's claimed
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
  `xynolog.protocol_data.BusRegistryTable` gains `may_emit`,
  `xynolog.protocol_data.annotations_region_cases` reads the new table, and
  `xynolog.service_texts` gains `gateway_messages_messages_not_emitted` and
  `gateway_messages_messages_emit_forbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- **Breaking:** A received number past the greatest
  finite double (`1e400`, `-1e400`, an integer of 400 digits,
  `1e9223372036854775808`) is no JSON off the stream as well as on it.
  `xynolog.model.json_value` refuses a text holding one anywhere, as it
  refuses a bare `NaN`, where it read it as an infinity or as the integer
  it is. So a response body holding one is malformed, where a member no
  schema names read past it; a cache's stored document holding one keeps
  nothing, where `StoragePersister.load` raised `ValueError` for one in a
  value or in an integer key, and kept an entry whose stamp had 400 digits;
  the sign-in store's file holding one is refused with the reader's
  `ValueError`, where `json_text` refused it; a JWT whose claims hold one
  has no claims, where those beside it were read; an issuer's answer
  holding one is no object, where its other members were read; and the
  discovery document is `not-json`, where it was `invalid`,
  `unsupported-version`, or read past a member it does not name. The
  stream reads its lines with `xynolog.model.line_value`, which holds such
  a number for the frame to be refused at the member that holds it, as
  before, by `xynolog.model.past_double`. The greatest finite double
  (`1.7976931348623157e308`) is a number. A raw character below U+0020 in
  a string, which Protocol now has every reader refuse, was refused by
  every reader already.
- **Breaking:** An annotation whose body holds a whole number past 2^53 in
  magnitude (`9007199254740993`, `9007199254740994`, 2^63, `1e21`) is
  refused, as `annotations/id-cases.json` now states: the id an annotation
  is built with raises `ValueError` for one, at the exact value the body
  holds, as an `int` or as a `float`, where it wrote an `int`'s digits and
  a `float`'s nearest double's. No builder's body holds a number, so no
  builder is refused. A whole number from -2^53 to 2^53 is written as its
  digits as before, so no id changes. `xynolog.protocol_data` reads a
  number spelled with a point or an exponent that states a whole number
  past 2^53 whose double is not (`9007199254740993.0`,
  `9.007199254740993e15`) as the `int` it states, where it read the double
  2^53. `AnnotationsIdCasesCasesItem` is now `AnnotationsIdCasesDerived`
  or `AnnotationsIdCasesRefused`.
- **Breaking:** Protocol 88fd682 (protocol#221): an account has one token in
  a process. `ServiceToken.token()` takes no `renewed`: it gives the token
  held until it is due, and a new grant after. `ServiceToken.renew(refused)`
  is what renews it: it gives the token held when that is not `refused` and
  not due, and makes a grant otherwise. Both take their turn after any grant
  under way, so whoever waited on a grant is given what it brought and makes
  none of its own. `AgentToken` renews its token, on its schedule and when
  the gateway refuses it, by naming the one it holds, where it had a grant
  made at once. So an agent and another client of its account made with one
  `ServiceToken` sign in on one grant, and a token that falls due, or that
  both are refused, is renewed for both by one, as Protocol's clock cases
  `sharedAccountToken` and `refusedAccountToken` hold.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Neo4jUri` is new: the type of `Neo4jGraphConfig`'s `uri` and of a knowledge
  base's external graph store's, each a string before. `NeptuneGraphConfig`
  and `GraphConfig`'s Neptune variant are gone, and Protocol's graph codec
  cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `protocol_data.graph_store_cases` reads
  Protocol's new `graph/store-cases.json`, what a graph store answers after a
  history of writes, as `GraphStoreCasesTable`. No SDK reaches a graph store,
  so the SDK runs none of its cases. protocol#223 and protocol#224 change
  nothing the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `WorkerMessages.factory` is new, of
  `WorkerMessagesFactoryItem`: the refusals of the factory that makes an
  engine's client. So are `WorkerMessages.said`, of `WorkerMessagesSaidItem`,
  and `WorkerMessages.stop_details`, of `WorkerMessagesStopDetailsItem`: the
  words an Anthropic refusal's `{said}` and a withheld answer's `{why}` are
  made of. `xynolog.service_tables.LIBRARIAN_MESSAGES`, a `LibrarianMessages`,
  holds the words of the Librarian's refusals to start.
  `xynolog.service_tables.INFERENCE_PROVIDER_KEYS`, an
  `InferenceProviderKeys`, says of each provider, by its name, whether it
  takes a key (`always`, `where-set` or `never`) and what it is called, each
  an `InferenceProviderKeysProvidersValue` whose `key` is an
  `InferenceProviderKeysProvidersValueKey` and whose `called` is a text.
  `protocol_data.librarian_messages` and
  `protocol_data.inference_provider_keys` read the two tables from Protocol's
  tree. `xynolog.service_texts` gains a function for each new text: the
  factory's, such as `worker_messages_factory_key_required(called=...)`; the
  Librarian's own refusals to start, `librarian_messages_boot_*`; the Worker's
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
  `xynolog.service_tables.WEAVER_MESSAGES`, a `WeaverMessages`, holds the
  Weaver's, and `protocol_data.weaver_messages` reads it from Protocol's tree.
  `xynolog.service_texts` gains a function for each placeholder of a logged
  field, `weaver_messages_logged_*`, such as
  `weaver_messages_logged_rebuild_malformed_fields_error(fault=...)`.
  `xynolog.required.said` is generated from Protocol's new
  `client/fault-words.json`, word for word what it was. The SDK types no table
  of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `gather.referenced_by` takes `motivation`, `offset` and `limit` by
  keyword, each left out unless it is given, and answers a
  `Cached[GetReferencedByResponse]`, where it answered the list of them all. A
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
  `yield` job to PDF are rows. `xynolog.service_texts` gains a function for
  each new text: its three errors, such as
  `worker_messages_errors_pdf_uncompiled(said=...)`, what is said of a compile
  that was ended, and the fields of its logged rows.
  `xynolog.timing.PDF_COMPILE_TIMEOUT_MS` is how long one run of the `typst`
  program may go on. The worker's prompt cases hold a prompt that asks again
  for a PDF whose source did not compile, with what it hands back
  (`WorkerPromptCasesRepair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `LibrarianMessages` gains `logged`, and
  `xynolog.service_texts` a function for each text a row fills, such as
  `librarian_messages_logged_text_scores_fields_resources(resources=...)`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `service_environment_boot_refusals_refusals_invalid` of
  `xynolog.service_texts` writes that line, and its last parameter is `fault`,
  where it was `members`: what `xynolog.required.said` says of the document's
  first fault, in place of a line for each way the document is not its
  schema's. The functions that wrote those lines are gone:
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
  its output relies on are rows, and `xynolog.service_texts` gains a function
  for each text a row fills, such as
  `worker_messages_logged_claim_declined_fields_domain`.
  `xynolog.timing.INFERENCE_TIMEOUT_MS` is how long a worker gives one
  generation, and `xynolog.timing.INFERENCE_HEARTBEAT_MS` how often it says
  again where a detection stands while it awaits one.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `xynolog.service_texts`,
  `worker_messages_errors_refused` is the error of a generation a provider
  refused, given what the provider is called, the status and the message, in
  place of `worker_messages_errors_ollama_refused`,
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
- Protocol ce5d8f8 (protocol#245): `protocol_data.inference_driver_cases` reads
  Protocol's new `inference/driver-cases.json`, what a driver of Google, OpenAI
  or Together sends and how it reads each answer, as
  `InferenceDriverCasesTable`. No SDK calls a provider, so the SDK runs none of
  its cases. `ServiceTelemetryTelemetryMetricsItem` gains `unit`, what a
  metric's values are in. `xynolog.timing.INFERENCE_LIMITS_TIMEOUT_MS` is how
  long a service asked for its engines' limits waits for what a provider says
  of one.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. `xynolog.retry.JOB` is
  the rule that says so, and it answers that the status is worth another
  attempt, where it answered that it was not.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `LibrarianHealth` requires `stream`, `stores` and
  `models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `LibrarianStoreAsked` and
  `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256):
  `service_texts.librarian_messages_boot_schema_unheld` is a Librarian's
  refusal to start with a model that holds no reply to a schema.
  `xynolog.timing.INFERENCE_SCHEMA_TIMEOUT_MS` is how long one that starts
  waits to learn whether its models hold a reply to a schema.
  `service_tables.LIBRARIAN_PLACES` is `librarian/places.json`, how many
  requests of a channel it answers at once and how many wait, and
  `service_texts.librarian_messages_failures_busy` is what it says to one more.
  The other messages it logs of its own have a function for each text they
  fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `protocol_data.identifiers_link_cases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as
  `IdentifiersLinkCasesTable`. The SDK writes and reads no link yet, so it runs
  none of its cases.
- Protocol 1e7bd6e (protocol#257):
  `xynolog.types.InferenceLimits.context_tokens` is the most input a model
  takes, which is its window but for a model of OpenAI's or Together's that the
  model catalogue says reads less.
  `xynolog.protocol_data.InferenceDriverCasesModelsValue` gains
  `max_input_tokens`, the most input a case's model reads, where the case states
  it.
- The package is checked with ruff 0.17.7 and tested with hypothesis
  6.170.44. What it requires of a program, with the `axioms` extra or without,
  is as it was.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- A trace with no `tracestate` leaves it unset. `telemetry.active()`, and the
  trace a frame whose arrival a tracer recorded is delivered in, set it to
  `None`, so what wrote the trace as it was given wrote `"tracestate": null`,
  which `TraceCarrier.json` refuses. Protocol's `telemetry` case found it.
- A held file is opened, and its size checked, before each sending's request
  is made. A resend of a file found another size was sent as a second
  `POST /resources` before it failed, and now fails with nothing sent.
  Protocol's `upload-held-resized` case found it.
- Every message a held job sends is in the job's own trace, wherever it is
  sent from (WORKER-CONTRACT T1). Its lifecycle, its commits and the question
  an unacknowledged commit asks were sent in whatever span was current, so
  code serving something else sent them in that other trace, and code in no
  span in none. A span of the job's own trace that is current where it sends
  is kept, so a worker's spans for the job still nest. Protocol's
  `worker/job-trace-elsewhere` case holds it.

## 0.8.3

### Added

- `xynolog.schema_texts`: the texts a service or the launcher validates
  against, each JSON as Protocol states it. `GATEWAY_OPENAPI` and
  `ARCHIVIST_OPENAPI` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `SERVICE_SCHEMAS` is the component schemas and the
  services' own, as JSON Schema draft 7. `CONTROL_SCHEMAS` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `STACK_SCHEMAS` is the same for a stack document, and
  `STACK_KIND_SCHEMAS` gives the `$id` of each kind's schema, with the project
  file's by its title.
- `xynolog.control`: a method's `params_schema` and `result_schema`, and a
  notification's `params_schema`, the `$id` of each schema it is read against.
  `xynolog.control_methods.CONTROL_ERROR_DATA_SCHEMA` is the error data's.
- `xynolog.http.archivist_http.CONNECT_SECONDS` and `READ_SECONDS`: how long a
  caller waits for the Archivist, its document's `x-xynolog-limits`.
- `xynolog.mcp_tools`: the tools `xynolog mcp` serves, from Protocol's
  `mcp/tools.json`. `TOOLS` is every `Tool` in the order `tools/list` gives
  them, each with its name, title and description, the client methods it
  calls, its read-only and destructive hints, and its input and output schema
  as JSON text.
- `xynolog.types.McpTools` and its parts, the type of Protocol's
  `mcp/tools.json`.
- `xynolog.channels.CHANNEL_SCHEMAS`: each channel, by its name, and the
  component schema the gateway validates a payload emitted on it against, `None`
  where it validates none, for every channel of Protocol's `bus/registry.json`.

### Changed

- **Breaking:** `ControlMethod` takes `params_schema` and `result_schema`, and
  `ControlNotification` takes `params_schema`.

## 0.8.2

### Added

- `xynolog.error_codes.CODE_VOCABULARIES`, each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `xynolog.service_groups.CONTROL_SERVICE_GROUPS`, Protocol's
  `control/service-groups.json`: the group each service role is in, as `xynolog
  status` shows them together and `--group` starts and stops them, each group's
  roles in the order status reads them.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `xynolog.service_tables.LIBRARIAN_FOLLOWED`,
  `xynolog.service_tables.SMELTER_APPLIED` and
  `xynolog.service_tables.WEAVER_FOLDED`, and the messages more than one
  service logs are `xynolog.service_tables.SERVICE_TELEMETRY_MESSAGES`. A
  confirmed knowledge base is logged from that shared row, so
  `xynolog.service_texts.service_telemetry_messages_logged_confirmed_fields_domain`
  and its `did` beside it take the place of
  `worker_messages_logged_confirmed_fields_domain` and its `did`. The logger's
  simple line states its {message}, so
  `xynolog.service_texts.service_telemetry_log_lines_logger_simple` fills it.
- `xynolog.service_texts`: a function for each text of the services' tables
  that is filled, beside `xynolog.service_tables`. Each of the text's
  placeholders is a keyword-only parameter, so mypy and pyright refuse a
  call that leaves one out or names one the text has not:
  `archivist_messages_refusals_unassigned_job(channel=..., job_id=...,
  resource_id=...)`. An event file's number is written in the table's
  `digits`.
- The Librarian's answer formats (protocol#157),
  `xynolog.service_tables.LIBRARIAN_ANSWER_FORMATS`, a
  `LibrarianAnswerFormats`, with the other tables the services keep to: the
  schema of one element a prompt asks a model for, by the prompt's name
  (`score`, `reference-suggestions`), as it is sent: the schema's body,
  without its `$schema` and `$id`.
- `xynolog.bus.heard(channel, carried)` is public, Protocol's `bus.heard`
  (protocol#156): what a typed read of `channel` gives for one thing its
  transport carried. A program that reads several channels as one stream, in
  the order they were delivered, reads each frame as its channel's with it.
  What was carried on another channel raises `TransportError`, coded
  `error`.
- `xynolog.namespaces._surface`: a protocol per namespace, generated from
  Protocol's `client/surface.json` (`FrameNamespace`, `BrowseNamespace`, …),
  a method per row taking the row's parameters and giving what its shape
  gives. `XynologClient`'s namespaces are annotated with them, so pyright and
  mypy hold a call to what the surface states, and each class conforms.
- A type of its own for each closed set of one word that is no union's tag,
  as the other SDKs have one: `ClientSecretFormGrantType`,
  `AnnotationContext`, `BodyOperationAddOp`, `WorkerHealthStatus` and the
  rest. A member that held the word in place is typed by it.
- `xynolog.types.JobEventKind`, Protocol's kinds of a delegation's event.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `xynolog.service_environment`: every environment variable a Xynolog service
  reads, beside its configuration document, a constant of its name
  (`XYNOLOG_BUS_LOG`). The bus log reads its variable by it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- `xynolog.retry.JOB`, the `job` rule of the retry table: whether a job a
  worker failed with a status is tried again. `RETRY_RULES` holds it.
- A held job's `accepted` says whether its claim accepts it.
- A held job's `description` is its params as the worker read them, typed
  by its verb (protocol#148, WORKER-CONTRACT R3): `HeldMarkJob.description`
  is a `MarkJobParams` and `HeldYieldJob.description` a
  `GenerationJobParams`, without what the dispatcher adds. They are the
  params the SDK already read to check them, so whoever holds the job reads
  them there and never decodes `params` again.
- `xynolog.http.gateway_http`, the gateway's routes as `openapi.json`
  states them (was private).
- `xynolog.error_codes.ControlErrorCode` and `CONTROL_ERROR_CODES`, why a
  request of the launcher's control API failed.
- `xynolog.white_space`: white space as the protocol's tables count it,
  `WHITE_SPACE`, `trimmed` and `collapsed`.
- `xynolog.control_methods`, generated from `control/methods.json`: the
  launcher's control API's version, each of its methods (`LAUNCHER_ABOUT`,
  `STACK_START`, …, each a `ControlMethod` with the models of its params and
  its result, whether it runs alone and the notifications it sends) and each
  of its notifications, and both by name. `xynolog.control` holds the
  classes.
- `xynolog.locales`, generated from `locales/registry.json`: `LOCALES`, each
  supported language's code, native name and English name, with
  `LOCALE_CODES` and `LocaleCode`.
- `xynolog.service_tables`: every table the services keep to (each service's
  messages, `service-environment`, `service-telemetry`, `jobs/budgets.json`
  and `storage.json`, `bus/reply-bounds.json`, `embedding/requests.json`,
  `worker/answer-formats.json`, the gateway's media token and response
  headers, the Archivist's layout and default entity types, the graph's
  schema), each read as its schema's model, which `xynolog.types` now holds.
  `SERVICE_TABLES` holds each by its file.
- `xynolog.http.archivist_http`: each of the Archivist's operations as an
  `ArchivistRoute`, its method and its path.
- `xynolog.http.oauth.stored_session_of(client_id, issuer, tokens)`: what is
  kept of a sign-in, for a caller that completes the redirect grant itself.
- `Bus.answer(operation, asked, handle)`, Protocol's wire `answer`, as
  `bus/answer-cases.json` states it and `tests/test_answer_cases.py` runs it:
  it hands a request that `frames` or `heard` read to `handle`, in the trace
  it was sent under, and sends what it answers on the operation's result
  channel, and a `CommandError` it answers on its failure channel as it is,
  under the request's correlation id. An exception `handle` raises is sent as
  a `CommandError` with the exception's message and nothing else, an empty
  one too. A failure states again the operation's `failure_names`
  (`Operation.failure_names`, generated) as the request states them. A
  refusal is never handled: it is answered `a frame on <channel> is not that
  channel's: ` and its first fault, when it carries a correlation id and its
  payload states each failure name as the failure allows it, a payload that
  is no object included when the failure names nothing; otherwise it is not
  answered. `answer` raises what the emit raises.
- `xynolog.error_codes.CONTROL_RPC_*`, each code of `control/rpc-codes.json`,
  and `control_rpc_code(code)` and `control_code_retryable(code)`: the
  JSON-RPC code each control error code is answered with, and whether a
  request it failed is worth sending again, generated from
  `control/rpc-codes.json` and `errors/codes.json`.
- `xynolog.discovery.DISCOVERY_URL_PATH`, where a launcher's discovery
  document is, generated from `client/surface.json`.
- `xynolog.required.decoded_as`: a value read as its schema and decoded,
  or the first fault that keeps it from being one, a value its decoder
  refuses with no fault the table states being malformed. `read_as`, a
  claimed job's params, a bus frame, a bus request's failure and a
  delegated job's completion learned from its status are read through it,
  where each decided that alone.

### Changed

- The census counts each call of pydantic's or the `json` module's reader
  outside `xynolog.model.json_value` against a stated table, so a new read of
  received or stored text that bypasses it fails the tests. Nothing the SDK
  does changes.
- **Breaking:** Protocol 716b8d1 (protocol#170): every text the SDK reads as
  JSON is read by one reader, `xynolog.model.json_value`, which refuses a
  bare `NaN`, `Infinity` or `-Infinity` as it refuses any other text that is
  no JSON. The stream's lines were read so already; every other text was
  read with pydantic's reader, which took each word for a float. So a
  response body holding one is malformed, where a `number` member held
  `nan`; a JWT whose claims hold `"exp":NaN` or `"exp":Infinity` has no
  expiry, and reads as expired, where it never expired, and so has one whose
  `exp` is past the greatest double (`1e400`, an integer no double holds),
  where `token_expiry` gave `inf` or raised `OverflowError`; the discovery
  document is `not-json`, its diagnostic the reader's own words (`expected
  value at line 1 column 1`) without pydantic's `Invalid JSON: `; a cache's
  stored document reads as nothing kept, where `StoragePersister.load`
  raised `ValueError`; the stored places a stream resumes from and the
  stored knowledge bases read as none, where those beside the word were
  kept, and so do open resources, where a word in a member no open resource
  names was read past; the sign-in store's file is refused with a
  `ValueError` where it was pydantic's `ValidationError`, as is one that is
  no JSON object; and an issuer's answer is none, so a device grant's
  `interval` is never NaN. The conformance driver reads the suite's lines
  by the same reader. `xynolog.http.oauth.seconds_in`
  gives a span only for a number from 0 to the greatest double: NaN, which
  passed it, and an integer no double holds, which raised `OverflowError`,
  give none.
- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord.service` and `LogsFollowResult.services` hold them.
- **Breaking:** the gateway's headers are two groups, those its operations are
  asked with (`REQUEST_HEADER_IDEMPOTENCY_KEY`, `REQUEST_HEADER_TRACEPARENT`,
  `REQUEST_HEADER_TRACESTATE`) and those they answer with
  (`RESPONSE_HEADER_CACHE_CONTROL`, `RESPONSE_HEADER_LINK`,
  `RESPONSE_HEADER_RETRY_AFTER`, `RESPONSE_HEADER_WWW_AUTHENTICATE`), in place
  of `xynolog.http.gateway_http`'s one group (`CACHE_CONTROL`,
  `IDEMPOTENCY_KEY`, `LINK`, `RETRY_AFTER`, `WWW_AUTHENTICATE`).
- **Breaking:** `Binary` is Python's own `bytes`, no `NewType`: a
  `ResourceRepresentation` is made with `data=` the bytes themselves. In JSON
  it is read from and written as the standard base64 of its bytes, padded, as
  Protocol's `json/binary-cases.json` states, which every SDK runs, where it
  was written as the bytes' UTF-8 text, which bytes that are no UTF-8 (`0xFF`)
  could not be.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  The HTTP transport's stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `malformed` at the member that holds
  it, where it delivered the frame with the number read as `inf`, or as an
  `int` no `float` holds. The member is named as any fault's is, a list
  adding no step (`payload.items.share`). A fault of the frame's own is
  found first, and of two such numbers the first the line holds. The
  `FrameRefusal` goes to the channel's readers with its `payload` `None`,
  as does any refusal whose payload holds such a number, and a request
  awaiting the frame's correlation id fails at once.
  `1.7976931348623157e308` is delivered. The stream reads a line as JSON
  alone: one holding `NaN`, `Infinity` or `-Infinity`, which pydantic's
  reader took for a float, is no JSON, and is told to `failures()` as what
  is not a frame, where it was delivered.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an
  `attempt`, a page, a format version, a sequence number or a `limit` below
  1; a `RequestId` below -(2^53 - 1). `ConformanceFailure.status` and
  `ConformanceStepWire.status` are typed `HttpStatus`, where each was `int`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. The bus log names an op by it, where it named it by
  its own `BusOp`.
- The bus log (`XYNOLOG_BUS_LOG`) writes to stderr, where it wrote to
  stdout, as every Xynolog SDK now does: a program's stdout is its own.
- A bus log line shows the trace what it says travels in, as Protocol's
  `service-telemetry/log-lines.json` states: an emit's, an upload's and a
  read's, the trace the traceparent it is sent with names; a frame's, the
  trace it is delivered in. A frame's line no longer shows the `_trace` its
  payload carried.
- **Breaking:** a trace is read and written as the wire carries one, W3C
  Trace Context, whichever propagator the process installed, or none
  (EVENT-BUS § Trace context on a relayed frame).
  `xynolog.telemetry.continuing` continues a carried trace with no
  propagator installed, or one that writes no W3C Trace Context, where it
  read the trace with the installed one. `xynolog.telemetry.trace_headers()`,
  and so every request, an emit among them, carries the `traceparent` and
  `tracestate` of the trace it is made in, and `active()` states that trace,
  where both took what the installed propagator wrote, and with no
  propagator a request carried no trace. Headers other propagators write
  no longer travel to the gateway, which reads W3C Trace Context alone:
  `baggage` among them, which OpenTelemetry's default propagators write
  beside the trace.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `ConformanceStepBackend.turned_away` is a
  `ConformanceStepBackendTurnedAwayRefused` (`Literal["refused"]`) or the
  object, where it was a `str` or the object.
- A held job whose claim's reply arrived in no trace has one of its own,
  begun for it alone as its reply is read (Protocol's WORKER-CONTRACT T1):
  `job.trace` is always a `TraceCarrier`, where it was `None` for such a job.
  Every message the SDK sends for a job on its own, a failure for params
  that are not its job type's, and the failure a worker that stops while it
  holds the job sends, is sent in the job's trace, whatever span the caller
  is in. The trace is the one the reply's arrival began: its
  `bus.recv:job:claimed` span, of no parent, begun through the tracer the
  process installed, so the operator's sampler sets its sampled flag. With
  no tracer installed it is written unsampled (`-00`), and its ids come from
  a cryptographic random source (`secrets`), never `random`.
- A frame that arrived in no trace is marked by a `bus.recv` span of no
  parent, where its span took whatever span was current where the stream
  was read as its parent.
- **Breaking:** a frame that arrived in no trace, on any channel, is
  delivered in the trace its `bus.recv:{channel}` span began only when the
  installed tracer records that span (protocol#149): `Frame.trace`, and so
  `Delivered.trace`, is `None` when the sampler drops it, where it was that
  unrecorded span's ids written unsampled (`-00`). With no tracer installed
  it stays `None`. A recorded span's trace is written as W3C Trace Context
  whichever propagator the process installed, where a propagator that writes
  no `traceparent` left the frame in none. A frame's own trace is read as
  W3C Trace Context the same way, and one whose arrival nothing recorded is
  delivered in the trace it brought, never the unrecorded span's. A held job
  whose reply arrived in no trace still states one (WORKER-CONTRACT T1): one
  begun for it alone when nothing recorded the reply's arrival.
- **Breaking:** a member that counts things is an `int`, where it was a
  `float`, as Protocol types it a bounded integer (protocol#144):
  `ListResourcesResponse`'s `total`, `offset` and `limit`, the `total` of
  `GetAnnotationsResponse`, `GetEventsResponse` and
  `GetAnnotationHistoryResponse`, `InferenceLimits`'s `context_tokens` and
  `max_output_tokens`, and `GenerationJobRequest`'s and
  `GenerationJobParams`'s `max_tokens`.
  `xynolog.namespaces.yield_.generation_stall_deadline_ms` takes an
  `int | None`. A count with a fractional part, a `limit` of 0, or one past
  2^53−1 is refused as malformed.
- **Breaking:** a `number` member is written as ECMA-262's Number::toString
  writes its double, as RFC 8785 writes a number (protocol#153), whatever
  text it was read as: a whole number below 10^21 as its digits (`3`, never
  `3.0`, and `123456789012345680000`, where it was `123456789012345683968`),
  a number of at least 10^-6 below that as a decimal with no trailing zero,
  and any other with an exponent that has its sign (`1e+21` and `1.5e+300`,
  where each was written as all its digits, `1000000000000000000000` and
  the 301 of the other; `1e-7`, where the bus log wrote `1e-07`). Negative
  zero is `0`, as it was. One writer does it, `xynolog.model.json_text`,
  each number by `xynolog.model.number_text`: an emit's body, the bus log's
  payload, the cache document in storage, an upload's `generated_by`,
  `xynolog.testing.retry_key_of` (its payload as an object, its names in
  order, where it was a list of each name with its value) and the
  conformance drivers' lines are written by it. `WireModel` no longer writes a whole `float` as an `int`:
  `model_dump(mode="json")` and `written` hold a `number` member as the
  `float` it is, and pydantic's own `model_dump_json` writes a number in
  pydantic's form, not the wire's. A test runs Protocol's
  `json/number-cases.json` over the wire: each case's text read off a
  gateway's stream as a `number` member, emitted again, and held to the
  text the emit's body writes, byte for byte.
- **Breaking:** an integer past 2^53 in magnitude is written as the double
  nearest it, by the rule above (protocol#154): `9007199254740993` as
  `9007199254740992`, and `10**21` as `1e+21`, where each was written as all
  its digits. A reader that holds a number as a double does not
  hold one exactly (I-JSON, RFC 7493 § 2.2). This is the text a payload's
  open members, a frame carried and emitted again, the bus log and the
  sign-in store write such a number as. So is an `integer` member's: Protocol
  bounds each one above at 2^53 − 1, but some state no lower bound, and one
  below −2^53 is written as its nearest double. One past the
  greatest double is refused with the `ValueError` an infinity is. The
  number-cases test runs each case a second time as a member a frame's
  payload carries without naming it, emitted again as the transport
  delivered it.
- The wire driver's frame line carries the trace the frame was delivered in
  (`trace`, the frame's `Frame.trace`), and none where it was delivered in
  none, as Protocol's `ConformanceDriverLine` states (protocol#151). A
  driver installs a tracer only with `OTEL_EXPORTER_OTLP_ENDPOINT` set, and
  its sampler is the one `OTEL_TRACES_SAMPLER` names, which OpenTelemetry's
  `TracerProvider` reads. The corpus walk passes over a frame a `carry` step
  writes as one the gateway never sends: one a client refuses, or one whose
  payload's `_trace` carries the trace it was sent in, where it said each is
  written for a client to refuse.
- The bus log writes each line from the `bus` of Protocol's
  `service-telemetry/log-lines.json`, where the SDK wrote it by hand: its
  head, its parts in the table's order, each cut to the table's
  `characters`, and the `LINGER` line's `lingerNote`. The operation a line
  names is the generated `BusOp`, and each part the generated `BusPart`.
- The corpus walk reads how a payload is turned away from the case itself,
  the `turnedAway` of a backend's `emit` step, as `ConformanceStepBackend`
  reads it: `refused`, or read without the members it names. Its hand table
  of turned-away payloads is gone.
- **Breaking:** `xynolog.bus.decoded(channel, payload)` reads a payload as a
  typed read of its channel reads it: held to the channel's shape first, so
  a member that holds a text the shape does not recognize (a failure's code
  from a later release) is read as absent, where it was refused. It gives
  the payload's first `Fault` in place of raising `ValidationError`.
- A service account's client secret form posts the grant the generated
  `ClientSecretFormGrantType` names, where it spelled `client_credentials`
  by hand.
- **Breaking:** each schema that holds a text, a number, a list or a map is
  a type of its own in `xynolog.types`, a `NewType` of what it holds, as the
  Go, Rust, Kotlin, Swift, Haskell and C# SDKs declare it: `AccessToken`,
  `Binary`, `ContentFormat`, `CursorsPath`, `EnginesWithLimits`,
  `EphemeralEventId`, `HttpStatus`, `Image`, `KbDid`, `LastEventIds`,
  `PersistedEventId`, `ReplyEventId` and `RunInstance`, where
  `ContentFormat`, `CursorsPath`, `EphemeralEventId`, `PersistedEventId` and
  `ReplyEventId` were each an alias of `str`. A type checker holds a value
  of one to it: `StoredSession(access=AccessToken(token), ...)`, where
  `access` was a `str`, and `ResourceUpload`'s `file` is a `Binary`, where it
  was `bytes`.
- `yield_.delegate` and the yield state unit's `generate` take
  `stall_deadline_ms` by position as well as by keyword, as the surface
  orders it.
- A kind of id's rule reads `\S` as the spec's ECMAScript does, every code
  point but ECMA-262's white space, as the table reads it and the other SDKs
  do: a `UserId` holds U+001C to U+001F and U+0085, which Python's `re` reads
  as white space and the rule refused.
- A request to the issuer, or to the gateway for whom a token names, that
  `http_request_timeout_ms` ends says so: `The issuer did not answer within
  30000ms`, `OIDC discovery for … got no answer within 30000ms`, as the
  gateway's requests and the other SDKs say it, where it said
  `TimeoutError()`. `why_unanswered` is given the HTTP library's errors alone.
- A test holds a value the table passes that a generated decoder refuses,
  which `required.decoded_as` says as malformed: a number member holding an
  integer no float holds. An integer beyond 2^53−1 (`1e300`) the table
  refuses itself, by the `maximum` Protocol states of every integer.
- **Breaking:** each error stream is typed to what it carries. A
  transport's `failures()` is `Events[TransportError]`, and the testing
  transport's `fail` takes a `TransportError`; a session's `errors()` is
  `Events[SessionError | TransportError]`; the mark and yield state units'
  `failure` is a `xynolog.errors.DelegationFailure`, new: a `JobError`,
  `BusRequestError` or `TransportError`, or `None`.
- A test walks Protocol's conformance corpora (`sdk/wire`, `sdk/live` and
  `worker/cases`) with no gateway, as the Haskell, Kotlin, C#, Swift and
  OCaml tests do: every case is a `ConformanceCase`, and every payload a
  frame states is read as a typed read of its channel reads it and written
  back as it was, a recorded event's as its channel's `event_payload`. A
  failure whose code no client knows is read without its code.
- **Breaking:** `CacheStatePending`, `CacheStateReady` and `CacheStateFailed`
  state their `status` as the one word each is, in place, as each tagged
  union's members do, and `CacheState` names `status` as its discriminator.
  `CacheStatePendingStatus`, `CacheStateReadyStatus` and
  `CacheStateFailedStatus` are gone: Kotlin and Go name no type for a
  state's word either.
- **Breaking:** the testing kit builds no timing record of its own: it takes
  the caller's, as the real client and session do. `create_test_client`
  requires `timing` (a `ClientTiming`); `create_test_session` requires
  `client` and `transport_timing` (a `TransportTiming`); and
  `ScriptedSessions` requires `client_timing` and `transport_timing`, which
  each session it builds keeps, as `HttpSessionFactory` does. The census
  that holds the library to making no record now holds the testing kit too.
- Each frame a `FaultyTransport` records in `emitted`, and delivers, is in
  the trace it was sent in (`Frame.trace`), as a gateway stamps it: a test
  can read the trace a client said something in.
- An emit the gateway does not answer in time says how long it waited in
  milliseconds, as `client/timing.json`'s `emitTimeoutMs` states it ("got no
  answer within 30000ms", where it said "30s").
- A key credential's grant holds its `grant_type` to the generated
  `ClientSecretFormGrantType`, as the secret's form does, where nothing
  checked the value it wrote by hand.
- A test checks that a kept access token or HTTP status is held to its own
  schema: an empty token, or a status below 100, is an entry the cache never
  kept.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. `Claims` fails
  it at once with `job:fail`, as deterministic, with "the params of a
  `<jobType>` job are not `<schema>`'s: " and the first fault as its error.
  It sends no `job:start`, hands the job to no one, and claims again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `annotation_id` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** `CacheState` is generated from Protocol's
  `client/types/CacheState.json` as `xynolog.types.CacheState`, where
  `xynolog.cache` declared it with `Pending`, `Ready` and `Failed`: its
  states are `CacheStatePending`, `CacheStateReady` and `CacheStateFailed`,
  frozen dataclasses built by keyword that state their `status`, as
  `CacheStateReady(status="ready", value=v)`. A `match` reads them as it
  did, as `case CacheStateReady(value=v)`. `CacheStateFailed`'s `error` is
  an `Exception`, whatever the fetch raised, as it was. None reads or writes
  JSON.
- **Breaking:** `JobEvent` is generated from Protocol's
  `client/types/JobEvent.json` as `xynolog.types.JobEvent`, where
  `xynolog.namespaces.follow` declared it: its events are
  `JobEventCreated`, `JobEventProgress`, `JobEventFailed`,
  `JobEventRefused`, whose `data` is a `JobEventRefusedData` where it was a
  `RefusedFrame`, and `JobEventComplete[C]`, where they were `JobCreated`,
  `JobProgressed`, `JobAttemptFailed`, `JobRefused` and `JobCompleted[C]`.
  Each is a frozen `WireModel` that states its `kind`, and `JobEvent` reads
  and writes the same JSON as in every SDK. `xynolog.namespaces.follow`
  exports `Delegation` and `follow` alone.
- **Breaking:** `get_binary_stream` and `browse.resource_representation_stream`
  return `xynolog.types.ResourceRepresentationStream`, generated from
  Protocol's `client/types/ResourceRepresentationStream.json` as every SDK's
  content method returns it, where they returned `xynolog.transport`'s
  `ContentStream`, which is gone. Its `stream` is a `ByteStream`, an
  `AsyncGenerator[bytes]`, read once, and its `content_type` the media type.
  The record is no context manager: its holder closes the stream, as
  `streamed = await transport.content.get_binary_stream(r)` and then
  `async with aclosing(streamed.stream) as pieces:` do, where
  `async with await transport.content.get_binary_stream(r) as stream:` did.
- The two client types' census is gone.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  as `xynolog.types.SearchState`, which `xynolog.state` exports;
  `xynolog.state.search` no longer does. Its `results` is a list, as the
  schema's array is everywhere else, not a tuple, and it refuses a member the
  schema does not state. Its own census is gone.
- Each `JobEvent`'s `kind` is typed `JobEventKind`, where each was its own
  `Literal`, as `CacheState`'s `status` is typed `CacheStatus`.
- `ChannelName` is Protocol's, generated in `xynolog.types`, where
  `xynolog.bus` stated it.
- **Breaking:** `Delivered` is generated from Protocol's
  `client/types/Delivered.json` as `xynolog.types.Delivered`, a frozen
  `WireModel` that refuses a member the schema does not state, where
  `xynolog.bus` declared a dataclass of its own; import it from
  `xynolog.types`. It carries no `status`: a reader tells it from a
  `FrameRefusal` by its class, as a `match` does. Its own census is gone.
- **Breaking:** `StoragePersister`'s `key` and `value` are the types an
  entry's key and value are, where they were `TypeAdapter`s:
  `StoragePersister(storage, storage_key, key=ResourceId,
  value=ResourceDescriptor)`. A stored value is held to the
  Required table before it is decoded, as Go's is: one with a fault there,
  such as a null where its schema allows only a text, is an entry the cache
  never kept, where the model read the null as absent. A `value` that is no
  shape of the protocol is refused as the persister is made.
- **Breaking:** every request waits the timing its caller resolved.
  `xynolog.timing` no longer has a constant for the 11 rows of
  `client/timing.json` a caller may set (`BUS_REQUEST_TIMEOUT_MS`,
  `INVALIDATION_WINDOW_MS`, `JOB_SILENCE_MS`, `JOB_STATUS_POLL_MS`,
  `EMIT_RETRY`, `HTTP_REQUEST_TIMEOUT_MS`, `STREAM_OPEN_TIMEOUT_MS`,
  `RECONNECT_MS`, `LINGER_MS`, `SEEN_EVENT_IDS_COUNT`, `LAZY_REMOVE_MS`): the
  default record, `ClientTiming()` or `TransportTiming()`, is their one
  value, and the package builds neither itself. The record is a required
  argument of every maker. `XynologClient(timing=)` and `Bus(transport,
  timing)` take a `ClientTiming`. A `TransportTiming` is taken as `timing=`
  by `HttpTransport`, `ServiceToken`, `AgentToken`, `http_discovery`,
  `sign_in_device`, `sign_out`, `begin_sign_in`, and `xynolog.http.oauth`'s
  `discover_issuer`, `post_form`, `refresh_at_issuer`, `renew_kept`,
  `revoke_at_issuer`, `begin_authorization`, `complete_authorization` and
  `sign_in_with_device_grant`, and as `transport_timing=` by
  `XynologSession`. `session_from_kept`, `HttpSessionFactory`, `describe_connection` and
  `complete_sign_in` take both `client_timing` and `transport_timing`, where
  the first two took them optionally. A caller's `http_request_timeout_ms` now
  bounds every request Protocol says it bounds, where these waited the
  table's 30 s: the issuer's discovery, every grant, a renewal and a
  revocation, a service token's discovery and grant, an agent's "who a
  token is", a launcher's discovery document (whose diagnostic names the
  deadline in milliseconds), and the connection description after a
  sign-in. A kept session's renewal backoff steps from its
  `transport_timing`'s `reconnect_ms`, where it stepped from the table's.
  The bus keeps its client's `bus_request_timeout_ms`: `client.wire.request`
  left without a `timeout_ms` waits the client's, where it waited the
  table's. `Claims` takes the client's wire, `Claims(transport, wire, run,
  accepts)`, and sends a held job's frames over it, where it made a `Bus` of
  its own. The free `xynolog.bus.request` takes its `timeout_ms` with no
  default.
- `as_read`, `fault_of` and `read_as` take a kind of id, an alias of a
  shape, a list of one, and a text, a number or a boolean, as Go's
  `required.ReadAs` does. `reader_of(declared)` is `as_read` of a `declared`
  whose shape is found once, for what reads many values of it.
- The sign-in store holds each entry to the Required table's `SignIn`
  (`as_read(SignIn, …)`), as every SDK does: an entry with a fault as
  Protocol's `SignIn` states it, such as an empty access token (an
  `AccessToken` is at least one character), is no sign-in.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec.providers` is a
  `dict[InferenceProvider, Provider]`, and `ServiceTelemetryTelemetry.sdk` is
  keyed by `ServiceTelemetryTelemetrySpansItemServicesItem`.
- `DiscoveryAbsentReason` says what each of its values means, as
  `client/discovery-absent.json` says it.
- A frame's refusal is `xynolog.types.FrameRefusal`, the type of Protocol's
  `client/types/FrameRefusal.json`, where `xynolog.transport` declared a
  dataclass of its own; import it from `xynolog.types`. It carries no
  `status`: a reader tells it from a `Delivered` by its class, as a `match`
  does.
- A value's first fault is `xynolog.types.Fault`, the type of Protocol's
  `client/types/Fault.json`, where `xynolog.required` declared a dataclass of
  its own. What every SDK says of it is `xynolog.required.said(fault)`, where
  it was `str(fault)`; the fault of the value that holds it is
  `xynolog.required.within(fault, name)`, where it was `fault.within(name)`.
- What `browse.files`, `gather.resource`, `match.search`, a session opened
  over a kept sign-in and a test session take for an option left out is
  generated from Protocol's `client/option-defaults.json`. The values are as
  they were.
- A schema a `$ref` names at a place within a file is one type, named where
  that place is stated, wherever it is referred to: the Archivist layout's
  trees are all `ArchivistLayoutEventStreamTree`, every error vocabulary
  whose codes state only their docs is `ErrorsCodesJob`, the SDK's telemetry
  instruments are `ServiceTelemetryTelemetryMetricsItemInstrument`, and the
  rest. The type each reference was given of its own
  (`ArchivistLayoutViewTree`, `ErrorsCodesSession`, …) is gone.
- An upload is a `PutBinaryRequest` (`xynolog.types`), the model of
  Protocol's `client/types/PutBinaryRequest.json`, where it was the dataclass
  `xynolog.transport.PutBinaryRequest`, with the members it had. It is
  validated as it is made, and refuses a member its schema does not name.
  `entity_types` is a `list[str]` or `None`, `None` when it is left out,
  where it was a sequence that was empty when left out; `generator` is a
  `OneOrMoreAgents`, an `Agent` or a `list[Agent]`, where it was an `Agent`
  or a sequence of them. What an upload sends is as it was.
- A resource's bytes, read whole, are a `ResourceRepresentation`
  (`xynolog.types`), the type of Protocol's
  `client/types/ResourceRepresentation.json`, where they were
  `xynolog.transport.Content`, with the members it had, `data` and
  `content_type`.
- `browse.engines()` is a `Cached[EnginesWithLimits]` of
  `xynolog.types.EngineWithLimits`, the types of Protocol's
  `client/types/EnginesWithLimits.json`, where it was of
  `xynolog.namespaces.browse.EngineWithLimits`: an engine's `engine` and
  `jobs` are its own, where they were its `entry`'s.
- A retry budget is `xynolog.types.RetryBudget`, the model of Protocol's
  `client/RetryBudget.json`, where it was `xynolog.retry.RetryPolicy`:
  `REFRESH_RETRY` and `TransportTiming().emit_retry` are one, and `retry_with_backoff` and
  `TransportTiming.emit_retry` take one. Its members are as they were.
- `ResourceUpload.file` is a `Binary`, the type of Protocol's bytes held
  whole, which is `bytes`.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- So is one in what the SDK reads beside a request's answer: the discovery
  document, a stored event's payload, the job anchor, the stored session,
  knowledge bases and tabs, the pending sign-in, a 429's body, the emit reply
  and an error's words. Each takes the way it already had for what does not
  read: no count, no entry, or the bare status.
- `Empty` and `Response` are `xynolog.model`'s, where they were
  `xynolog.channel`'s.
- `GetAnnotationsResponse`'s `motivation` is absent or a `Motivation`.
  Protocol no longer allows it to be null: a null for it is refused as
  malformed.
- The element of an answer format (`WorkerAnswerFormatsFormatsItem`'s
  `element`) carries Protocol's description of it.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- `OpenResource` is `xynolog.types.OpenResource`, in place of
  `xynolog.stored.OpenResource`. Its bounds are held by the required table as
  the registry reads what it stored.
- What is kept of a sign-in is `xynolog.types.StoredSession`, in place of
  `xynolog.session.HeldSignIn`; a changed one is made with `model_copy`.
- A sign-in pending its redirect is `xynolog.types.PendingAuthorization`, and
  its issuer `xynolog.types.PendingAuthorizationIssuer`, in place of
  `xynolog.http.oauth.PendingAuthorization` and `IssuerEndpoints`.
  `discover_issuer` and `sign_in_with_device_grant` give the issuer as one,
  and `stored_session_of` takes one.
- Where each stream was is `xynolog.types.LastEventIds`, in place of
  `xynolog.stored.LastEventIds`.
- `xynolog.resume.is_place(scope, event_id)`, whether `LastEventIds` holds
  the id as the place reached in the scope, in place of
  `is_recorded_event_id(event_id)`. The stream and the places kept both ask
  it.
- `claims.vitals()` is a `xynolog.types.WorkerVitals`, the type Protocol
  states, in place of `xynolog.claims.WorkerVitals`: its times are the
  protocol's text, and the job it holds is a `xynolog.types.WorkerActiveJob`,
  in place of `WorkerEngineHealthActiveJob`. `ActiveJob` is gone. A host's
  health is `WorkerEngineHealth(engine=…, jobs=…, **dict(vitals))`.
- A list of resources, and a search for them, are cached by the request each
  sends, `BrowseResourcesRequest` and `MatchResourcesRequest`, in place of
  `xynolog.namespaces.live.ResourceFilters` and `ResourceSearch`.
- A claim refused is a `xynolog.types.ClaimRefusal`, in place of
  `xynolog.claims.ClaimRefusal`. It is a model, made by keyword:
  `ClaimRefusal(code=…, message=…)`.
- A stall is a `xynolog.types.HeldJobStall`, in place of
  `xynolog.claims.HeldJobStall`: its `held_since` and `last_activity_at` are
  the protocol's text, to the millisecond, where they were `datetime`s.
- A trace as the wire carries it is `xynolog.types.TraceCarrier`, in place of
  `xynolog.transport.TraceContext`: a frame's `trace`, a delivered payload's,
  a held job's, and what `xynolog.telemetry` reads and continues.
- A held job holds `record`, the `xynolog.types.HeldJobRecord` its claim
  handed it. Its `job_id`, `job_type`, `resource_id`, `params`,
  `completed_units`, `unit_cursors`, `retry_count` and `max_retries` are
  read-only properties of that record, generated from it:
  `completed_units` is the record's list, where it was a tuple, and
  `HeldMarkJob.job_type` and `HeldYieldJob.job_type` are properties, where
  they were class attributes.
- `KbPlacement` is where a knowledge base's stack runs, in place of
  `DiscoveredKBPlacement`, `RootPlacement`, `KnowledgeBaseStatusPlacement`
  and `TargetKind`, and `InferenceProvider` who serves a model, in
  place of `EngineProvider`, as Protocol names them.
- A held job says what it reached as the types Protocol states:
  `checkpoint(JobCheckpoint(completed_units=…, unit_cursors=…))`, in place of
  `checkpoint(completed_units, unit_cursors=None)`;
  `fail(error, JobFailure(failure_class=…, completed_units=…, unit_cursors=…))`,
  in place of `fail(error, *, failure_class=None, completed_units=None,
  unit_cursors=None)`; and `cancel(JobReached(completed_units=…,
  unit_cursors=…))`, in place of `cancel(completed_units=None,
  unit_cursors=None)`. Each of `fail`'s and `cancel`'s is optional.
- A default the service owns is no longer sent when the caller leaves it
  out, and the service's own applies (protocol#109): `browse.resources` and
  `match.resources` no longer send `limit` 100 and `offset` 0,
  `gather.annotation` no longer sends `contextWindow` 2000 (nor `options`
  when none is stated), and `match.search` no longer sends
  `useSemanticScoring` true. A stated value is sent as stated, and a list or
  a search stating a limit of 100 is no longer the one stating none.
  `xynolog.namespaces.live.LIST_LIMIT` is gone.
- `xynolog.sign_in_store.System` is gone: `state_dir` takes Protocol's
  `xynolog.types.System`.
- `xynolog.control.ControlSender` is `xynolog.types.ControlSender`, the type
  of its schema.
- `Pending`, `Ready` and `Failed`'s `status` is Protocol's
  `xynolog.types.CacheStatus`.
- What discovery reads is the models Protocol names, in place of
  `xynolog.discovery`'s own: `parse_discovery_document` gives a
  `xynolog.types.DiscoveryState` (a `DiscoveryAbsent` or a
  `DiscoveryManaged`), a transport's `read` a `DiscoveryRead` (either, or a
  `DiscoveryUnchanged`), and `subscribe_discovery` a `DiscoveryDiff`, in
  place of `xynolog.discovery.Absent`, `Managed`, `Unchanged`,
  `DiscoveryState`, `DiscoveryRead` and `DiscoveryDiff`. Each is a model,
  made by keyword with its `kind` (`DiscoveryManaged(kind="managed",
  kbs=…)`), and its knowledge bases and addresses are lists, where they were
  tuples.
- An upload's `UploadProgressStarted` and `UploadProgressProgress`, and
  `ConformanceDriverLineProgressProgress`, state `total_bytes` as an
  `int | None`: the total is stated when the source states its length, as
  every upload's does today.
- The timing a caller may set is two records generated from
  `client/timing.json`, `xynolog.timing.ClientTiming` and
  `xynolog.timing.TransportTiming`, each member named as its row is.
  `xynolog.client` still exports `ClientTiming`, whose `bus_request_ms` is now
  `bus_request_timeout_ms`. `TransportTiming`, which `xynolog.http` exports,
  replaces `xynolog.http.Timing`: `http_request_ms` is now
  `http_request_timeout_ms`, and `stream_open_ms` is
  `stream_open_timeout_ms`.
- `session_from_kept` and `HttpSessionFactory` take `client_timing` and
  `transport_timing`, the timing of the client and of the transport they build.
- `Cache` no longer takes `save_debounce_ms`: it saves `SAVE_DEBOUNCE_MS`
  after its values last changed.
- `StoragePersister` no longer takes `max_bytes`: a document larger than
  `MAX_STORED_BYTES_COUNT` loses the entries received longest ago, until it
  fits.
- `subscribe_discovery` takes `interval_ms`, in milliseconds, where it took
  `interval`, in seconds, and may be left out: it is then
  `DISCOVERY_INTERVAL_MS`. `xynolog.discovery.DISCOVERY_INTERVAL_MS` replaces
  `xynolog.discovery.DISCOVERY_INTERVAL`, which was in seconds.
- `HoverDwell`'s `delay_ms` may be left out: it is then `HOVER_DELAY_MS`.
- Each rule of `xynolog.retry` reads Protocol's `retry/rules.json`, which
  the package carries as the generated `xynolog.types.RetryRules`, where it
  restated the table's statuses and methods.
- Protocol is pinned at protocol#134:
  - `xynolog.types.RequestFailureCode` (a `BusRequestErrorCode` or a
    `TransportErrorCode`) is why a request failed, and
    `DelegationFailureCode` (one of those, or a `JobErrorCode`) is why a
    delegated job's follower ended without its result. The `code` of the
    failure a `Delegation` raises is a `DelegationFailureCode`.
  - `xynolog.retry.FOLLOW`, the table's `follow` rule, which
    `RETRY_RULES` holds, is asked about a `RetryFacts`'s new `code`.
    `RetryRules` requires `follow`.
  - **Breaking:** a follower whose ask for its job's status fails asks
    again at its next `job_status_poll_ms` only when `FOLLOW` names the
    code (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`,
    `unavailable`). Any other failure ends it with that `BusRequestError`
    or `TransportError`, and the job is not cancelled. It used to ask again
    after any failure.
  - **Breaking:** `XynologBrowser.set_active_kb` and `sign_in` raise
    `xynolog.errors.UnknownKbError`, which names the id (`kb_id`), for an
    id the registry holds no entry of, and change nothing it holds or keeps.
    `set_active_kb` used to store the id as the active one and build no
    session, and `sign_in` kept tokens for it.
  - **Breaking:** `XynologError` carries no `code`: each class of a
    vocabulary carries its own (`TransportError`, `BusRequestError`,
    `JobError`, `SignInError`, `SessionError`, `IdentityUnverifiableError`,
    `SpanRefusedError`), and `UnknownKbError`, a caller's mistake, carries
    none. Read `code` from the class that has it.
  - **Breaking:** `xynolog.types.BrowseFilesResponse` is gone, as it is
    from Protocol. `browse.files` returns `BrowseDirectoryResultResponse`,
    which now refuses a member its schema does not state.
  - **Breaking:** an upload's bytes are a `xynolog.types.ByteSource`: its
    `open`, which opens them afresh as a generator of bytes, and its
    `length`, or `None` where it is not stated. `put_binary` and
    `yield_.resource` take no whole bytes: `xynolog.transport.byte_source_of`
    makes a source of them. Each sending opens the source again (a resend
    after no answer, and after a renewed token, included), and each opening
    is closed however its sending ends. A source that states no length is
    sent in chunks, with no `Content-Length`. `PutBinaryRequest` is a frozen
    dataclass, no longer a `WireModel`.
  - **Breaking:** an upload's size is its source's length, and its
    progress counts the source's bytes; both used to be the whole request's.
    An upload whose source states no length reports no `total_bytes`, and
    its span and bus log line carry no size.
  - **Breaking:** `xynolog.http.content.form_of` gives the upload's fields
    as text by their names in `ResourceUpload`, without its bytes, in place
    of a `ResourceUpload`. The testing double's `PutBinary` holds the bytes
    the source gave as `data`.
  - **Breaking:** an upload whose source cannot be opened, fails as it is
    read, or gives more or fewer bytes than the length it states ends with a
    `TransportError` of code `error`, reported on the failures stream, its
    cause the source's own error. It is not sent again. Whatever the source
    raised used to escape unconverted, and a length it broke was refused by
    the HTTP library and retried as a dropped connection.
  - An opening of an upload's source that fails to close no longer changes
    how the upload ends: one the gateway made resolves with its resource, and
    a failed one fails as it did. The failure to close is reported on the
    failures stream as a `TransportError` of code `error`, its cause the
    source's own error. It used to escape from the upload.
  - An upload of no bytes reports, after its start, that 0 are sent.
  - The conformance driver takes `upload-unsized`: `upload`, its bytes a
    source that states no length.
  - `BrowsePanelOpenEvent` carries an optional `anchor_rect`.
- **Breaking:** the SDK takes protocol#136: `xynolog.types.ByteSource` is
  either kind of an upload's bytes, `os.PathLike[str] | ProducedBytes`.
  - A held file is its path, an `os.PathLike[str]` such as a
    `pathlib.Path`. Its length is the size of the file the SDK opens as the
    upload begins, and the first sending reads that opening. Each later
    sending opens it afresh and reads it from its first byte. Each opening
    is closed however its sending ends, or once the upload is over when no
    sending read it.
  - A file that cannot be found or opened, or that is not a regular file, a
    directory or a device among them, ends the upload with a
    `TransportError` of code `error`, its cause the error that said so,
    where one did, and it is not sent. It has no size: its upload reports
    `started` with no `total_bytes`, in a `content.put` span with no
    `content.size_bytes`, before it fails, over the transport and the
    testing double alike. A file whose size changes as it is sent gives
    other than its length, and fails as any such source does.
  - `ProducedBytes` is the class that was `ByteSource`, unchanged;
    `byte_source_of` makes one. The testing double reads a held file as the
    transport does.
- The SDK takes protocol#137.
  - One upload of a held file has one length, the size the file has when
    the upload begins. A sending that opens the file and finds another size
    fails the upload with a `TransportError` of code `error` before it gives
    a byte, its cause a `ValueError` that says so, reported on the failures
    stream; it is not sent again. No release sent a held file otherwise.
  - **Breaking:** `XynologBrowser.sign_out` and `remove_kb` raise
    `xynolog.errors.UnknownKbError`, which names the id, for an id the
    registry holds no entry of and no sign-in is stored for, and change
    nothing it holds or keeps and publish nothing. They used to accept any
    id. A sign-in stored for an id the registry holds no entry of is
    forgotten as any is, and `sign_out` revokes it.
  - `byte_source_of` is Protocol's `byteSource.byteSourceOf`, its name
    unchanged.
  - The conformance driver takes `upload-held`, `upload` of a file the
    driver writes and keeps, given as its path, and `resize-held`, which
    rewrites that file.
- `XynologBrowser` follows what another context writes to its storage, as
  protocol#140 states it (`session/registry-cases.json`, `writtenElsewhere`),
  save which knowledge base is active, which is each registry's own: it
  holds the knowledge bases the storage holds, and writes nothing back; when
  the active one is removed elsewhere it activates the first left, or none,
  as its own removal does; when the active one's sign-in is deleted
  elsewhere its session ends and it stays active with none; and when a
  sign-in is stored elsewhere for the active one while it holds no session,
  it opens one. Another context's `ACTIVE_KEY`, and the sign-ins of the
  other knowledge bases, change nothing it holds. It followed only what is
  open and last viewed.
- A test counts at a gateway on a real socket what a session's ask of who
  its token is, and a read, send when the connection the HTTP client kept is
  closed with no answer, and again on the next: each reaches the gateway
  twice, so the SDK's one resend is the only one and httpx sends none
  beneath it (`TRANSPORT-CONTRACT.md` § Failures). The test gateway says
  which connection each request came on (`Asked.connection`).
- The save-debounce, job-silence, refresh-window, request-deadline and
  device-grant tests run on the still clock (`run_still`), where only the
  test moves time: each holds that a wait has not ended a millisecond before
  it is due, and has at the instant it is due. They ran on a clock real time
  moved too, so a loaded host could outlast their margins. The device
  grant's tests settle on the grant waiting out its interval, the loop's
  next timer, not on 30 ms of real time. The exactly-once delivery case over
  the wire settles once every stream a handoff retired is closed and a last
  event is delivered after the rest, not on a quarter second of quiet. The
  test of an upload cancelled while its connection is stalled waits on the
  gateway's stall, not on its source going quiet, and holds no bound on what
  the source gave: how much the HTTP stack takes before it blocks is the
  host's.
- The corpus walk compares each value written back as the wire writes it
  (`xynolog.model.json_text`), so a number by its text. It took a float
  written back for any number equal to it.
- **Breaking:** a NaN or an infinity a shape of the protocol holds is
  refused as it is written, with the `ValueError` `json_text` raises: in a
  `number` member emitted or sent, in a payload's open members, and in a
  value a cache keeps. pydantic's JSON mode made one `None`, so it was
  written as `null`. JSON has no text for one (RFC 8785, protocol#153). A
  signal to the client's own bus (`browse.click`, `mark.submit`, …), and
  anything `EventBus.publish` publishes, raises it too, in the signal's own
  call, and nothing is published: a signal returns nothing, and its payload,
  never written as text, delivered the NaN to the client's own parts. A
  test emits each, signals each (`browse.click` with a NaN in its
  rectangle), and keeps one, and holds that each is refused and none is
  sent, delivered or stored.
- **Breaking:** a cache that keeps its values writes a value as its persister
  keeps it when the value is put in, so `Cache.set` and `Cache.patch` raise
  the writer's refusal for one it cannot write, and the cache holds what it
  held. They returned, and the debounced save raised later, where no caller
  heard it. `CachePersister` has `written(key, value) -> str`, and its
  `save` is given each value as `written` wrote it; `StoragePersister`
  writes the value once, as it is put in. `Cache.attach` writes what the
  cache already holds before it takes the persister, and raises the same
  refusal.
- Every JSON text the SDK writes is written by `json_text`: a stored
  session, the registered knowledge bases, the open and last viewed
  resources, the stream's places, the pending sign-in, the subscribe and
  media-token request bodies and an upload's entity types. pydantic's JSON
  writer wrote them, and would have written a NaN or an infinity as `null`
  or `Infinity`.
- **Breaking:** the sign-in store (`tokens.json`) is written in the one
  layout every SDK writes it in, byte for byte, the text Protocol states
  (protocol#160): every object's members sorted by key at every depth, by
  UTF-16 code unit as RFC 8785 sorts them, those of a member that is not a
  sign-in among them; each number and string as `json_text` writes it (`1.0` is
  `1`, and what is not ASCII is written as it is, as `JSON.stringify`
  writes it); two spaces of indentation, a member written `"key": value`,
  an empty object `{}` and an empty array `[]`; and one newline at the end.
  pydantic wrote it, with each object's members in the order they were read
  and a sign-in's in `SignIn`'s field order, and each number in pydantic's
  form (`1.0`). The store's tests run Protocol's `layout` table: the text
  written for each document, and each file the store never writes over.
- **Breaking:** a read of the sign-in store fails when `tokens.json` holds,
  anywhere, a number no double holds (`1e400`), as it fails on a file that
  is not a JSON object (protocol#168): a stack's `held`, and the read every
  keep, renewal and forget makes first. pydantic read such a number as an
  infinity, so a sign-in beside it was held, and only a write refused the
  file. The store's tests read a stack of every file the `layout` table
  refuses, and that read fails.
- Forgetting a stack the store holds as JSON `null` removes it, as every
  other member is removed. The store took a `null` for no member, so the
  file kept it.

### Fixed

- `xynolog.testing.FaultyTransport` marks each frame's arrival as
  `HttpTransport` does (`telemetry.received`, a `bus.recv:{channel}` span in
  the trace it was sent under), and delivers it in the trace that returns. A
  reply, sent under none, is in the trace its arrival began when the installed
  tracer records it, so a job held over the double is in that trace, and a
  parent-based sampler records what is done for it. It was delivered in no
  trace, and the job held in an unsampled one of its own.
- A session asks the gateway who its token is once, whatever status it is
  answered with: a 503 or another status the transport rule retries is the
  gateway's word, and is not asked again. Only an ask that got no answer is
  sent once more (`HttpTransport.ask_who_its_token_is`; Protocol's
  `session/cases.json` `startup`). It was sent again on such a status, so a
  gateway that could not answer was asked twice. `Exchange.begin` and
  `Exchange.answer` take the `Resend` that says when a request is sent again.
- Removing a knowledge base revokes the sign-in it forgets at its issuer, as
  signing out does (RFC 7009, at the sign-in's `revocation_endpoint`, where
  it states one), in the background: forgetting waits on no issuer, and one
  that refuses or does not answer changes nothing the registry holds or
  keeps. It forgot the sign-in and told nobody.
- An event that carries an annotation a resource's annotation list lacks
  adds one to the list's `total` as it adds the annotation at its end, so
  what a client keeps of the list counts what it lists; one that replaces an
  annotation keeps the total. The total stayed what the list was fetched with.
- `InMemoryContent.put_binary` fails a source as the HTTP transport does,
  by the transport's own reading of it: a source that cannot be opened or
  read, or that gives fewer or more bytes than the length it states, ends
  the upload with a `TransportError` of code `error`, its cause the
  source's own error, releases what it opened, and stores nothing. It
  raised the source's error as it was, and stored whatever a source gave
  whatever length it stated.
- The mark and yield state units end a delegated job however its follower
  ends. A job whose follower raised an error that is none of a follower's,
  neither a `JobError`, a `BusRequestError` nor a `TransportError`, was left
  looking under way: still delegating or generating, its id and its progress
  held. It now ends as a failed job does, its progress cleared, with no
  `failure`, and the error is raised on from the unit's task.
- `XynologBrowser` asks whether an activation was overtaken after its last
  wait, the close of a session left live, where it asked before that close
  and passed over a knowledge base whose entry was gone by then. A removal
  makes another the one meant as it removes the entry, so the one meant
  always has an entry: one removed during that close builds no session, as
  before, and the activation the removal began takes over. A test removes
  one there.

## 0.8.1

### Changed

- `cryptography` has no upper bound, so `xynolog` installs beside a project
  that takes cryptography's next major version.
- PyPI's Documentation link opens the README as of the release, and its
  Changelog link this file.
- The README is PyPI's page for the package: it says what the SDK is, how to
  install it and take releases up to the next minor, and then shows a first
  program before signing in and the eight verbs. How the SDK itself is
  checked moves to CONTRIBUTING.md, which the README's last line links to.
- The README links to the repository's files at the release's tag, so its
  links resolve on PyPI and show the files as of the release.
- The README's coverage badge reads the package: `make test-python` measures
  the tests, and CI uploads the report to Codecov.
