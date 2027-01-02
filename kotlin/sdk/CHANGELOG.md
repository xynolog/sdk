# Changelog

The changes to the Xynolog SDK for Kotlin, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Representation`, its constructor needs a `checksum`, which is never null.
- **Breaking:** `ServiceTables.ARCHIVIST_LAYOUT` states every kind of file
  there is in a knowledge base's folder, as `files`: where it is, how it is
  written, the schema it keeps to, and who writes it (protocol#343). Its
  project file and the files that had a table of their own, `chosenFiles`, are
  among them. A log's place is its `directory`, where it was its `path`, and
  `stackDirectory` is where the stack's documents are. What the Archivist makes
  again from the record is a table of its own,
  `ServiceTables.ARCHIVIST_DERIVED`.
- **Breaking:** of the functions of `ServiceTexts`,
  `archivistLayoutFilesInferencePath` takes the place of
  `archivistLayoutStackInference`, `archivistLayoutStreamsResourceDirectory`
  that of `archivistLayoutStreamsResourcePath`, and so of a principal's and a
  conversation's, `archivistLayoutFilesAnchoredTextPath` that of
  `archivistLayoutChosenFilesAnchoredTextPath`, and so of a message's and a
  given text's, `archivistDerivedFilesViewPath` that of
  `archivistLayoutViewPath`, and `archivistDerivedFilesStorageUriPath` that of
  `archivistLayoutStorageUriIndexPath`.
  `archivistLayoutFilesResourceEventsPath` and three more give the place of a
  file of events.
- **Breaking:** what a word of the Steward's rules means is stated with the
  rules (protocol#351). `ServiceTables.STEWARD_RULES` has `definitions`: each
  word that is defined, and each way for it to be so.
  `ServiceTables.STEWARD_WORDS` has `facts`, the words that need code of their
  own, where it had `predicates`. A part of a rule is a `StewardRulePart`,
  whose word is any there is.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `mayStillRun` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun.

### Fixed

- A client's own bus is given a reply before the request that awaits it has it,
  by `HttpTransport` and by `FaultyTransport`. What a program published as soon
  as its request was answered could be heard before the reply.
- Closing a transport tells every request that waits that no reply comes, and
  ends every listener's frames. With two or more waiting, or listening on two
  or more channels, it could throw a `ConcurrentModificationException` and leave
  the rest waiting.

## 0.8.5

### Added

- `xynolog.types.ResourceOrigin`: the address a resource came from (`address`,
  an absolute URI) and how that address was learned (`learned`, the new
  `xynolog.types.OriginLearned`: `Given`, `Read` or `Stated`). An upload
  states one as `PutBinaryRequest.originatedFrom`, which a Java caller sets on
  its builder, and its form carries it as JSON text in the field
  `originatedFrom`. One that states none sends no such field (Protocol
  c307272, protocol#267).
- The sdk conformance driver's `put` takes `originatedFrom`, an object, for
  Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `client.job.create(job, askedOf)` asks for a job, a `JobDescription`, and
  answers with the job, which its caller need not follow. `job.take(job,
  instrument)` takes one that waits, and `job.complete(job, result, instrument)`
  and `job.release(job, reached, instrument)` end the attempt of whoever holds
  it. Each is answered with whether it was `accepted` and the `job` as it
  stands, so somebody who comes too late is told who has it, and nothing fails.
  Each has its future for Java.
- `client.job.workers()`: the accounts whose programs take jobs, and what each of
  their workers accepts. `client.browse.profiles(dids)`: everybody a knowledge
  base knows by name, or those of some DIDs, for whoever is to ask somebody by
  name.
- `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText` take
  `askedOf`, whom the job is asked of, null for anybody.
- `xynolog.jobs.Worker`: one of the things a program runs that take jobs, with
  the `id` it was made with, what it `accepts`, and its `engine` and `limits`
  where it has them. A program makes each once, when it starts, and gives it to
  `job.claim` of whatever client it has. So the job in hand, and an end that was
  not answered, outlive a client that is replaced. A client tells the queue which
  workers it runs before any of them claims, and again when that changes, and
  ends what a killed run of the program left.
- A held job is given back with `release`, with the units it reached: it waits
  for somebody again, and no try is spent.
- What was made for a job, by the record and by nobody's word: the `made` of a
  `Job` that ended, a `JobMade`, which counts the annotations or names the
  resource or the text.
- `xynolog.jobs.jobDescription`: what a job asks for, read from the job.
- A resource's scope carries the recorded cancellation of a job,
  `Channels.JOB_CANCELLED`, whose event's payload is a `JobCancelledPayload`
  (protocol#273), and that a job was given back, `Channels.JOB_RELEASED`, whose
  event's payload is a `JobReleasedPayload` (protocol#328).
- `JobsStateUnit`: every job of a knowledge base, or of one of its resources,
  as one `JobsState` a program reads and watches: this client's own and
  everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each
  change as the dispatcher announces it.
- `client.job.list(page)`, and `listFuture` for Java: one page of the jobs a
  knowledge base's queue has, or of one resource's, oldest first, the ended
  among them (protocol#274 and protocol#290). Its `JobListRequest` states a
  `limit`, 1 to 200, and the place the page begins `after`: the `next` of the
  page before. It gives a `JobListResponse`; one with no `next` is the last.
- `client.job.announce()`: every `job:announce`, a job as the queue has it
  after a change, or the id of one the queue has let go of (protocol#290).
- A job's `metadata` has a `revision`, which each change of the job raises, and
  the `params` of a job of one annotation name it, as `annotationId`
  (protocol#290).
- Who asked for a stop, and when: `cancelRequested` of a `JobRunning` and of a
  job that ended after it was asked for, a `JobStopRequested` (protocol#273,
  protocol#276 and protocol#328).
- `SpecificResource` has a `selector`: the passage of its source it names, as
  a generation's citation states it (protocol#271).
- `ServiceTables.WORKER_GENERATION_CHOICES`, a `WorkerGenerationChoices`: the
  tasks and the structures a generation can be asked for, each with the label
  a client offers it by (protocol#272).
- A resource can hold several files, and each representation's `rel` says what
  it is for. An upload takes further files beside the resource's display as
  `PutBinaryRequest.representations`, each a `PutRepresentationRequest`: its
  bytes, `format`, `rel` (an `AddedRepresentationRole`), `storageUri` and
  `language`. Its progress is one count of the bytes of them all, whose total
  is absent when a source of them states no length.
- `yield.representation(resourceId, data)` adds one more file to a resource
  there is, over the content transport's `putRepresentation`. It is an
  `Upload`: its progress ends with that resource's id, and awaited it gives the
  `AddRepresentationResponse`, the representation as the resource holds it.
- A read of a resource's bytes by the `checksum` of one of its
  representations: `browse.resourceRepresentation`,
  `browse.resourceRepresentationStream`, and the content transport's
  `getBinary` and `getBinaryStream`, with their futures for Java. Given none,
  each reads the display's, as before.
- `xynolog.resources.primaryRepresentation` and `primaryMediaType`: a
  resource's display, the representation whose `rel` says so, and its media
  type, or null when it has none. Java calls each on the class `Resources`.
- `InMemoryContent` keeps a resource's further files, gives each back by its
  checksum, and records a `PutRepresentation`. A file for a resource nobody
  stored fails as `not-found`, and one of bytes the resource holds is answered
  with the representation that holds them.
- The media type `application/vnd.apple.drawing`.
- The sdk conformance driver's `put` and `upload` take `representations`, a
  list of further files.
- `ServiceStatus` has a `container`, a `ServiceContainer`: the container a
  service runs in, by its name, the image it was started from, the most memory
  it may use and when it was started (protocol#281).
- `ServiceTexts` gains a function for each answer the Archivist gives a file
  added to a resource, such as `archivistMessagesHttpRepresentationPlaceTaken`,
  and for its refusal of new content sent to another place than the display's
  (protocol#277).
- `xynolog.types.Instrument` (protocol#279): one thing an act was done with,
  such as a model, a text extractor, an application or a pen. It has a `name`,
  and may have a `provider`, a `version` and `settings`: numbers, texts, and
  true or false, each an `InstrumentSettingsValue`, under names of the writer's
  choosing. It is the caller's own word, which the knowledge base records
  beside who acted, and never checks. An `Annotation`, a `ResourceDescriptor`
  and a `Representation` have the `instrument` of the act that made them, and a
  `StoredEventResponse` its own.
- The calls that record something take an `instrument`, last and optional, as
  do their futures for Java: `frame.addEntityType`, `frame.addEntityTypes`,
  `frame.addTagSchema`, `mark.annotation`, `mark.delete`, `mark.archive`,
  `mark.unarchive`, `mark.updateEntityTypes` and `bind.body`, and a held job's
  `commit`, `complete`, `fail` and `release`. An upload states one as
  `PutBinaryRequest.instrument`, each further file its own as
  `PutRepresentationRequest.instrument`, and a clone as
  `CreateFromTokenOptions.instrument`. Each call says its own, and none is kept
  for the next. An end the SDK says of itself carries none.
- The sdk conformance driver's `put` and `upload` take an `instrument`, and so
  does each of their `representations`. The worker conformance driver's
  `commit`, `complete`, `fail` and `release` take one.
- `cloneFormat` and `storageFileName` of `xynolog.mediatypes`, which were
  internal: the format a clone is stored in, by its source's media type, and a
  file name made from a title in a format, or null for a format the registry has
  no row for. They are for a program that proposes a place, as
  `yield.createFromToken` asks for one. Java calls them on `MediaTypes`.
- `PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind of
  id of its own, with `PrincipalDid.parse`.
- `ArchivistStreamName` (protocol#296): what a log of a knowledge base's record
  is called: `resources/` and a resource's id, `vocabulary`, or `principals/`
  and the DID of a person or an agent. The Archivist's routes gain those that
  read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `ServiceTexts` gains a function for the Archivist's refusal to start over an
  event file that is in no log, `archivistMessagesBootMisplacedEvents`, and
  those for what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `ConformanceStepBackendBackend` gains `Added`.
- `ServiceTexts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory` (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `yield.message` uploads one as a turn, `yield.turn` makes a
  resource the knowledge base has a turn, and `mark.nameConversation` names the
  conversation. Their ids are kinds of their own, `ConversationId`, `TurnId`,
  `RunId` and `CallId` of `xynolog.identifiers`, and the caller makes them.
- `client.conversation`, a `ConversationNamespace`: what is recorded of a model
  run over a conversation (protocol#303). `startRun` says what the model is
  given and shown, `callTools` each tool it calls, with its arguments, a
  `ToolArguments` of any JSON, `returnTool` what came of one, and `endRun` that
  the run ended with no answer. Each has a `Future` form for Java.
  `yield.givenText` keeps a text a model is given, its instructions or the
  definitions of its tools: the same text is one resource.
- `browse.conversations`, `browse.conversation` and `browse.conversationRun`:
  live queries of the conversations a knowledge base has, of one, as a
  `Conversation`, and of one run over it, as a `ConversationRunDetail`
  (protocol#303). They are asked again when a turn is added, a conversation is
  named, and a run starts or ends.
- A `ResourceDescriptor`, a `ScoredResource` and a `ResourceCreatedPayload` have
  a `madeAs`, which says that a resource was made as a `Message`, as
  `Instructions` or as `ToolDefinitions`, and `browse.resources` takes
  `madeForConversation`, which admits those alone, or none of them
  (protocol#303).
- `InMemoryContent` keeps a message and a given text as resources, and gives a
  conversation and a run as `seedConversation` and `seedConversationRun` stored
  them. It records a `PutMessage`, a `PutGivenText`, a `GetConversation` and a
  `GetConversationRun`.
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `GatewayMediaTokenClaims` has the `checksum` of the file a media token opens,
  a `GatewayMediaTokenClaimsChecksum`, and `ServiceTexts` gains a function for it,
  `gatewayMediaTokenClaimsChecksum` (protocol#314).
- `xynolog.channels.CHANNEL_FACTS`: every channel's `ChannelFacts`, by its name.
  A channel's facts are what its payload is (`shape`, a `ChannelShape`), the
  schema a payload emitted on it is validated against (`validate`), its `kind`,
  `audience` and `effect`, whether it never crosses the wire (`inProcess`), who
  may emit it (`mayEmit`), whether its emitter may say what they did it with
  (`instrument`), how it is delivered (`delivery`), and the stamps its payload's
  schema declares (`stamps`). An event of the record's `shape`, a
  `ChannelShape.StoredEvent`, gives its `RecordStream`: what the stream it is in
  is of (`kind`), and the member of the event that says which one (`namedBy`).
  What is absent is null.
- `Channels.MARK_COMMIT`, `Channels.WEAVE_APPLIED` and `Channels.BUS_RESUME_GAP`
  say what the bus registry says of them.
- `client.yield.anchoredText(resourceId, data)`, and the content transport's
  `putAnchoredText`: the text of a file whose bytes are not its text, such as a
  PDF, with the place of each word, added as one of its resource's files
  (protocol#307). A `PutAnchoredTextRequest` says which bytes it was read from,
  as `contentChecksum`, and, where those have a text already, which one it
  `replaces`. A `Representation` has a `contentChecksum`, which says of an
  anchored text what it was read from.
- `client.yield.delegateAnchoredText(resourceId, params, askedOf)`: asks a worker to
  read a file for its text, and follows the job (protocol#308). Its result, an
  `AnchoredTextJobDone`, says what became of the text.
- `xynolog.resources.unpackAnchoredText(data)`: the text and the place of each
  word that such a file holds, or the decline that says why there is none. Java
  calls it on the class `AnchoredTexts`.
- `xynolog.annotations.textUnder(anchored, rectangle)`: the text under a
  rectangle on a page, for the quote of an annotation drawn there. It refuses a
  text with an item outside it, as `annotationOfSpan` does.
- `xynolog.annotations.pdfFragment(rectangle)` and `pdfRectangle(selector)`: the
  `FragmentSelector` that holds a rectangle on a page of a PDF, and the rectangle
  one holds, or null (protocol#329). A rectangle that no reader would find is
  refused with an `IllegalArgumentException`.
- `InMemoryContent` takes an anchored text, records what it was given as a
  `PutAnchoredText`, and refuses one as a knowledge base does. Its
  `representations(resourceId)` gives what a resource holds, for a test to answer
  the resource's description with. Its `seedAnchoredText` says what a read of the
  resource's anchored text gives.
- `Channels.JOB_ASK`, by which a service has the queue hold a job that a rule
  asks for, and `JobRule`, the rule: a job's `metadata` and the events of its
  attempts name it where nobody asked for the job (protocol#311). `ServiceTables`
  gains what the service that asks goes by: `STEWARD_FOLLOWED`, `STEWARD_RULES`
  and `STEWARD_WORDS`.
- `ServiceTexts` gains a function for each refusal of an anchored text, such as
  `archivistMessagesHttpRepresentationTextReplaced`, and for what a worker says
  of a file it reads.
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods, for the workers of a
  machine (protocol#295). `ControlMethods.WORKERS_LIST`,
  `ControlMethods.WORKERS_ADD`, `ControlMethods.WORKERS_REMOVE`,
  `ControlMethods.WORKERS_GIVE` and `ControlMethods.WORKERS_WITHDRAW` are for
  the workers this machine runs: each is a `MachineWorker`, which can be added,
  removed, and switched on or off for one knowledge base.
  `ControlMethods.IDENTITY_WORKERS_LIST`,
  `ControlMethods.IDENTITY_WORKERS_GRANT` and
  `ControlMethods.IDENTITY_WORKERS_REVOKE` are for the workers that other
  people run and one knowledge base lets in, each an `IdentityWorker`.
- `StackStartParams`, `StackStopParams` and `LogsFollowParams` take a `worker`,
  the name of the one worker that is meant. `ServiceStatus` and `LogRecord`
  have it too, for a worker's row and a worker's line (protocol#295).
- `WorkerPool` states the `workers` a machine provides beside those of its
  knowledge bases, each with the engine of each kind of job, as `JobEngines`
  has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `RepresentationNotAcceptable`: a 406's body, which says why a resource has
  nothing of the media type asked for (protocol#339).

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`.
  `ServiceTables.ARCHIVIST_LAYOUT` names it, as `folder`, and says where its
  project file and its stack's documents are, as `projectFile` and `stack`.
  `ServiceTexts.archivistLayoutStackInference` gives the place of an Inference
  document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `ServiceTexts.archivistLayoutStreamsResourcePath` and
  `ServiceTexts.archivistLayoutChosenFilesAnchoredTextPath` give the paths.
- **Breaking:** the package `xynolog.protocoldata` is gone from the artifact:
  only this repository's tests read Protocol's printed tree, through a loader of
  their own. The types of the tables the SDK carries stay, in `xynolog.types`.
- **Breaking:** a representation's `rel` says only what it is for.
  `RepresentationRel` has `Display`, `Source` and `AnchoredText`, and
  `Original` and `Derived` are gone. A resource's primary representation is its
  display, wherever it is among them, and nothing when it has none: it was the
  first of them. So the media type an open resource is given, and the one a
  clone made by `yield.createFromToken` keeps, are the display's. An SDK of
  this version refuses a resource whose representation a service still says is
  `original` or `derived`, and an SDK of 0.8.4 or earlier refuses every
  resource whose display says `display`.
- **Breaking:** the `memory` of a stack document's `ResourcesLimits` is a
  `MemoryLimit`, where it was a `String`. The constructor, `copy` and
  `componentN` of `ServiceStatus` take `container` after `containerState`, so a
  later argument given by position shifts (protocol#281).
- **Breaking:** the interface `ContentTransport` has `putRepresentation`, and
  its `getBinary` and `getBinaryStream`, and their futures, take a `checksum`,
  null for the display's bytes. The interface `YieldNamespace` has
  `representation`, and the `resourceRepresentation` and
  `resourceRepresentationStream` of `BrowseNamespace`, and their futures, take
  the `checksum`. A class that implements one must have them too, and Java,
  which sees no default, passes `null` for none.
- **Breaking:** `Upload` is generic in what it is answered with:
  `yield.resource` and `putBinary` give an `Upload<CreateResourceResponse>`.
- **Breaking:** the constructor, `copy` and `componentN` of `PutBinaryRequest`
  take `representations` before `entityTypes`, and those of `ResourceUpload`
  take `representation` and `representationFields` before `format`.
  `InMemoryContent`'s records `GetBinary` and `GetBinaryStream` hold the
  `checksum` they were given, null for none.
- An upload's form carries what it states before its files, which came between
  its fields.
- An upload of a file whose `format` holds a line break is refused as an
  `error`, and nothing is sent. What followed the line break was sent as a
  header of the file's part.
- The live queries that show resources, `browse.resource`, `browse.resources`
  and `match.resources`, ask again when a representation is added to one or
  removed from it.
- **Breaking:** Protocol c307272 (protocol#267):
  `ResourceDescriptor.originatedFrom` and `ScoredResource.originatedFrom` are
  a `ResourceOrigin`, where each was a `String` that no released service
  wrote. A reader built on an SDK of 0.8.4 or earlier refuses a reply that
  holds one. `YieldCreateCommand` and `ResourceCreatedPayload` gain the same
  member, null unless it is stated. The constructor, `copy` and `componentN` of
  `PutBinaryRequest`, `ResourceUpload`, `YieldCreateCommand` and
  `ResourceCreatedPayload` take it after `generationPrompt`, so a call that
  gives a later member by position changes meaning or no longer compiles.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `client.job.status`, and its future for Java, give a `Job`, where they gave a
  `JobStatusResponse`, which is gone, and `JobStatusResponseStatus` with it.
  `Job` is a sealed interface: a `when` over it tells the states apart, such as
  a `JobComplete`. A job's id, type, requester and creation time are in its
  `metadata`, and its `params` are there too. Only a `JobComplete` has a
  `result`, and only a `JobFailed` an `error` and a `failureClass`. A
  dispatcher that answers the old shape is refused: a follower that asks one
  for a job's status ends with `error`.
- **Breaking:** a `YieldJobDone` states its `citations`, those made, and its
  `citationsDropped`, those the model wrote that were not (protocol#271): its
  constructor and its `builder` take both, after `truncated`. A worker that
  completes a `yield` job states both, and a completion without them is
  refused.
- **Breaking:** the constructor, `copy` and `componentN` of `JobCancelRequest`
  take `userId`, which the gateway states and a client does not, before
  `jobId`, and those of `SpecificResource` take `selector` before `purpose`, so
  code that gives or takes a later member by position no longer compiles or
  reads another member.
- **Breaking:** the interface `JobNamespace` has `announce`, `list`, `create`,
  `take`, `complete`, `release` and `workers`, with the futures of all but the
  first, and `BrowseNamespace` has `profiles` and `profilesFuture`, which a class
  that implements one must have too. `ChannelName`, `UnscopedChannelName`,
  `ScopedChannelName` and `OperationName` have the new channels, so a `when` over
  one that names every value without an `else` no longer compiles.
- **Breaking:** a `Delegation` gives the job itself (protocol#328): a `Job` each
  time the queue has changed it, as it was asked for first, and awaited, the
  `JobComplete`. It gave a `JobEvent` for each frame a worker sent, and has no
  type parameter now. A job that waits again after a failure is given as that,
  with its `lastAttempt`, and a job that failed or was cancelled is given before
  the follower fails with it. A follower gives up on no job by itself: whoever
  has it may be a person. So `yield.delegate` takes no stall deadline.
- **Breaking:** `job.claim(worker, options)` takes a `Worker`, and `ClaimOptions`
  holds waits alone, so it may be left out, or null from Java. It took what the
  worker accepts (protocol#328).
- **Breaking:** a held job has no `start`: claiming it is what starts it. Its
  `complete` and `fail` give a `JobReply` once the queue has answered, and say
  the end again until it does, where they returned once it was sent. A held job
  has no `cancel`: asked to stop, it says `release`. Its `annotationId` is gone,
  and `cancelled` turns true as well when the queue no longer has the job held in
  this attempt (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** `job.cancel`, which takes an `instrument`, answers with a
  `JobReply`, and so does its future for Java (protocol#328).
- **Breaking:** a `MarkJobDone` states what was `found` and not what was
  `persisted`, and a `YieldJobDone` names no resource: the job's `made` says what
  the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and `instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `attempt` beside the `jobId` (protocol#328).
- **Breaking:** `mark.annotation`, and its future for Java, take a
  `MarkAnnotationRequest`, where they took a `CreateAnnotationRequest`. It has
  the same `motivation`, `target` and `body`, and names the job an annotation is
  written for by its `jobId` and `attempt` (protocol#328).
- **Breaking:** a `MarkStateUnit` and a `YieldStateUnit` hold the `job` as it
  stands, which `dismissJob` lets go of, in place of its id, its progress and its
  outcome, and `requestDelegate` and `generate` take `askedOf` (protocol#328).
- **Breaking:** `BusRequestErrorCode` has `NotRegistered`, of a claim by a worker
  the queue was not told of, and no `Unauthorized`: no account is refused a claim
  for what it is (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** an `EngineEntry` and an `EngineWithLimits` have no `jobs`:
  `job.workers()` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- **Breaking:** a held job sends a batch again when nobody answers its commit
  (protocol#302), where it asked the record whether the batch's last annotation
  was there. `commit` and `commitFuture` do so for up to twice
  `markCommitTimeoutMs`, two minutes unless a claim states another, and then
  fail as the last sending did. The record's refusal fails a commit at once.
  `ClaimOptions` has a new `markCommitAgainMs`, how long a commit waits to send
  its batch again after any failure but a timeout, which is followed at once. A `mark:commit-ok` that cannot be read is no longer a
  yes: the batch is sent again, once. A commit that still waits when its job's
  attempt is ended, or `Claims.stop` is called, ends at once as `bus.closed`.
  `DurabilityEvidence` is gone, and the `durability` of a completion and of a
  failure with it. `JOB_COMMIT_CHANNELS` names the replies of
  `mark:commit` alone: a worker that asks for an annotation names the replies of
  `browse:annotation-requested` itself.
- **Breaking:** Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`,
  which `SupportedMediaType` gains as `AudioMp4`. A `when` that names every
  value without an `else` names it too.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `MarkArchiveCommand` has no `storageUri` and no `keepFile`, and
  `MarkUnarchiveCommand` has no `storageUri`. `mark.archive` and
  `mark.unarchive` never sent one. The service text
  `archivistMessagesRefusalsUnarchiveWithoutFile` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `yield.resource` and `yield.createFromToken` fail for such a place, and a
  generation that names one fails once its content is made. `ServiceTexts` gains
  the words of the refusal, `archivistMessagesRefusalsStorageUriHidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `ServiceTexts` gains the words of the refusal,
  `archivistMessagesHttpContentRangeNotSatisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `annotationOfSpan` and `annotationOfResource` take no `generator`,
  and `PutBinaryRequest`, `ResourceUpload` and `YieldCreateCommand` have none.
  An annotation that states a `creator`, a `generator`, a `wasAttributedTo` or
  an `instrument` of its own is refused. What a generator's `provider`, `model`
  and `parameters` said, an `Instrument` says in its `provider`, `name` and
  `settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `AgentSoftware` has no `provider`, `model` or `parameters`, and `AgentPerson`
  no `nickname`, `email`, `emailSha1` or `homepage`; neither has a `rest`.
  `AgentOrganization` is gone. An agent's `id` is required. The `generator` of
  an `Annotation`, a `ResourceDescriptor` and a `ResourceCreatedPayload` is one
  `Agent`, never a list, and a `ResourceClonedPayload` has one; both payloads
  always state `generator`, `creator` and `wasAttributedTo`. This SDK refuses
  an agent that has any other member, as a log written by an earlier release
  may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: the gateway refuses an emit of one. A worker's account needs
  no role.
- **Breaking:** the interfaces `FrameNamespace`, `MarkNamespace` and
  `BindNamespace` take the `instrument` in the calls named above and in their
  futures: a class that implements one must take it too. Java, which sees no
  default, passes one or `null` to each of those futures, and to a held job's
  `commitFuture`, `completeFuture`, `failFuture` and `releaseFuture`.
- **Breaking:** the constructor, `copy` and `componentN` of a type that gains
  an `instrument` take it where Protocol lists it, which in most is before
  members the type had: in a `StoredEventResponse` before `resourceId`, in a
  `CreateFromTokenOptions` before `archiveOriginal`. Code that gives or takes a
  later member by position no longer compiles or reads another member.
- Of the refusals in `ServiceTexts`,
  `archivistMessagesRefusalsAnnotationWithProvenance` takes the place of
  `archivistMessagesRefusalsAnnotationWithCreator`,
  `archivistMessagesRefusalsExecutorNotSoftware`,
  `archivistMessagesRefusalsGeneratorNotExecutor`,
  `archivistMessagesRefusalsMultiAgentAnnotation` and
  `archivistMessagesRefusalsMultiAgentCreate`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` requires a `storageUri`, after
  `content`, as its `builder` does, and `yield.createFromToken` sends it as it
  is given. The SDK made the place from the clone's title, at the root of the
  working tree, so two clones with one title shared a file, and a title with no
  letter a to z and no digit failed.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave `Unit`. `frame.addEntityType` gives `true` for a
  type the knowledge base did not have, and `frame.addTagSchema` for a schema
  that is new or differs from the one under its id; each gives `false` where
  there was nothing to change. `frame.addEntityTypes` gives the types that were
  new, in the order they were given. The `Future` form of each does too, and so
  does the interface `FrameNamespace`, for a class of a caller's own that
  implements it. An Archivist that does not say is refused.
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
  log, where it had a `resourceId`. `SmelterApplied` and `WeaverFolded` state
  which kinds of log each service follows, as `follows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `ServiceTexts`, `archivistLayoutStreamsResourcePath`
  takes the place of `archivistLayoutEventStreamPath`,
  `archivistMessagesHttpResourceEventsBadRequest` that of
  `archivistMessagesHttpEventsBadRequest`, and
  `archivistMessagesHttpResourceEventsReadFailed` that of
  `archivistMessagesHttpEventReadFailed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `yield.resource` and `yield.createFromToken` fail as `conflict` for a place
  where a file of other bytes is, or where a resource has one, though it be
  archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `ServiceTexts` gains the words of the refusals,
  `archivistMessagesRefusalsStorageUriTaken`,
  `archivistMessagesHttpUploadPlaceEmpty` and
  `archivistMessagesHttpRepresentationPlaceEmpty`.
- `InMemoryContent` replaces no file either: bytes a resource does not hold
  yet, sent to a `storageUri` where a file is already, fail as `conflict`, as
  they do at a gateway, and nothing of that upload is stored. A test that
  uploads twice gives each upload a `storageUri` of its own. An upload it
  refuses reports first that its bytes were sent, as one over HTTP does.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `referencedBy` of a `GetReferencedByResponse` is of
  `IncomingReference`s, each an `AnnotationReference`, which takes the place of
  `GetReferencedByResponseReferencedByItem`, or a `ConversationReference`. Each
  says which it is by its `kind`, and a reply whose references have none is
  refused.
- **Breaking:** the interface `ContentTransport` has `putMessage`,
  `putGivenText`, `getConversation` and `getConversationRun`, and
  `BrowseNamespace`, `MarkNamespace` and `YieldNamespace` have the methods
  above. A class that implements one must have them too, with the `Future` form
  of each that has one. A `when` over a `ChannelName`, an `OperationName` or a
  `ContentCall` that names every one without an `else` no longer compiles.
- **Breaking:** the constructor, `copy` and `componentN` of
  `BrowseResourcesRequest` take `madeForConversation` before `offset`, and those
  of `ResourceDescriptor`, `ScoredResource` and `ResourceCreatedPayload` take
  `madeAs` before members they had, so code that gives or takes a later member
  by position no longer compiles or reads another member (protocol#303). A
  `WeaverHealthReconcileSummary` has the `conversationsChecked` in the same way,
  after `resourcesChecked`.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential.
- **Breaking:** an address that opens one file takes the place of the media
  token (protocol#314). `client.auth.mediaUrl(resourceId, checksum)`, and
  `mediaUrlFuture` for Java, take the place of `mediaToken` and
  `mediaTokenFuture`, and give a `MediaUrl`. Its `url`, under the gateway's base
  URL, opens the one file of the resource that has the `checksum`, for what is
  given an address and nothing else, such as a media player or a download link.
  It does so for as long as its `expiresInSeconds` says, counted from when it
  was asked for, and each call asks the gateway for a new one. The token opened
  every file of a resource, and a program made the address of it itself. A
  gateway of the same Protocol is needed.
- **Breaking:** the interface `GatewayOperations`, and `HttpTransport` with it,
  has `getMediaUrl` and `getMediaUrlFuture` in place of `getMediaToken` and
  `getMediaTokenFuture`, and the interface `AuthNamespace` has `mediaUrl` and
  `mediaUrlFuture`: a class that implements one must have them too.
  `StubGateway.mediaUrl` says what `getMediaUrl` answers, in place of
  `mediaToken`, and its `calls` name the checksum after the resource. The
  constructor and the `builder` of `MediaTokenRequest` take a `checksum`, and
  those of `MediaTokenResponse` an `expiresInSeconds` (protocol#314).
- The sdk conformance driver takes `media-url`, a `resource` and a `checksum`,
  in place of `media-token`, for Protocol's `sdk/wire/media-url`.
  `ConformanceStepBackendBackend` gains `AddressOpened` (protocol#314).
- `mark.delegate` and `yield.delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a drop,
  an announcement was refused, or the queue let go of the job. An ask that failed
  and may yet be answered is made again after `jobAskAgainMs`.
- **Breaking:** a `JobError` always has the `jobId` of its job, where a stalled
  one's could be null, and its constructor takes one (protocol#309).
- **Breaking:** the `jobStatusPollMs` of `ClientTiming` is `jobAskAgainMs`, and
  how long `JobsStateUnit` waits to list again after a failure that may pass, as
  before (protocol#309). The constructor, `copy` and `componentN` of
  `ClientTiming` have it third, where `jobSilenceMs` was.
- **Breaking:** `xynolog.channels.CHANNEL_FACTS` takes the place of
  `CHANNEL_SCHEMAS`, which gave a channel's `validate`, and of
  `PERSISTED_EVENT_PAYLOADS`, which gave the `payload` of an event of the
  record's `ChannelShape.StoredEvent`.
- `BRIDGED_CHANNELS` and `RESOURCE_SCOPED_CHANNELS` name the channels they did,
  in the order of the bus registry's event map.
- **Breaking:** `client.browse.resourceAnchoredText` reads the text from the
  resource's files, and never waits (protocol#307). It is one request, for the
  resource with `Accept: application/vnd.xynolog.anchored-text+json`, and the
  knowledge base chooses the text that was read from the display's present bytes
  (protocol#339). An answer is never `unknown`: a resource nobody has is a
  request that fails.
- `client.browse.resourceGraph` asks for the resource with
  `Accept: application/ld+json` (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `HeldYieldJob`'s `description` and the `params` of a
  `YieldJobDescription` are each a `YieldJobParams`, which is a
  `GenerationJobParams` or an `AnchoredTextJobParams`, and a `yield` job's result
  may be an `AnchoredTextJobDone`.
- **Breaking:** a `YieldJobFilter` has `params`, which say what the jobs it
  admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `engine` of a `WorkerEngineHealth` may be null: a worker's
  engine that reads files for their text has no model. A `WorkerEngineConfig` is
  one of the two (protocol#308).
- **Breaking:** an `ExtractionMethod` may be `Transcribed`, a text somebody wrote
  out, and is no longer `TextPassthrough` (protocol#307). The anchored text's own
  type, `application/vnd.xynolog.anchored-text+json`, is a `SupportedMediaType`.
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `no-last-event-id`. The client asks once more for what it holds of the
  resource, and resumes from there afterwards. It learns the same way of what
  was recorded while its stream was down, or while nobody observed the
  resource, where nothing had come on the scope before. That gap carries no
  `lastEventId`, so `lastSeenId` of a `BusResumeGap` is a `String?`.
  `metadata`, a `BusResumeGapMetadata?`, is new, and its `sequenceNumber` is
  the last event the gap stands for. `BusResumeGap.builder` takes neither:
  each has a function of the builder's.
- **Breaking:** the constructor, `copy` and `componentN` of `StackStartParams`
  and `StackStopParams` take `worker` after `group`, those of `LogRecord` after
  `service`, and those of `ServiceStatus` after `role`, so a later argument
  given by position shifts (protocol#295).
- **Breaking:** `ControlErrorCode` has `UnknownWorker` and `WorkerNameTaken`,
  so a `when` that names every one of its codes names those too (protocol#295).
- A resource's name has at least one character and at most 1,024
  (protocol#338): the `name` of a `PutBinaryRequest` and of a
  `CreateFromTokenOptions`, and the `title` of a `GenerationJobRequest`, which
  the document a job writes is called by. What an act was done with is bounded
  too: at most 16 of `Instrument`, each with at most 64 `settings`, whose names
  have at most 64 characters, and at most 256 characters in its `name`, its
  `provider`, its `version` and each text among its settings. The `model` of an
  `Engine` has at most 256 too. A knowledge base refuses what is longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `ExtractionDeclinedReason`, `JobDeclinedReason` and `SmeltSettledReason` gain
  `LanguageNotTaken`. An SDK of 0.8.4 or earlier refuses a reply that says so.

### Removed

- **Breaking:** `client.job.pollUntilComplete` and `pollUntilCompleteFuture`,
  `JobPollOptions` and the `jobSilenceMs` of `ClientTiming` (protocol#309).
  `mark.delegate` and `yield.delegate` give a job's end when it comes, and
  `JobsStateUnit` each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `client.job.queued`, `progress`, `complete` and
  `fail`, the streams of them, with `JobEvent`, its `kind`, a `JobEventKind`,
  `JobCompleteCommand` and `JobFailCommand`; `JobErrorCode.Stalled`; the stall deadline of a generation, with
  `Timings.GENERATION_STALL_FLOOR_MS`, `Timings.GENERATION_STALL_PER_TOKEN_MS` and
  `Timings.GENERATION_STALL_ASSUMED_TOKENS_COUNT`; and
  `Timings.DELEGATE_SILENCE_MS`. `client.job.announce()` gives each job as it
  stands.
- **Breaking:** `Claims.health` (protocol#328): `Claims.vitals()` is what a worker
  can say of itself, and its `Worker` states its engine and what it accepts.
- **Breaking:** `xynolog.jobs.willRetryAfter` (protocol#328), for the dispatcher
  alone decides whether a job is tried again.
- **Breaking:** the realm's role `xynolog-worker` (protocol#328): the queue asks
  who a worker is, and for no role.
- **Breaking:** package `xynolog.discovery`, and `xynolog.http.httpDiscovery`
  (protocol#317). They read the document a launcher wrote of the knowledge
  bases it manages, for Xynolog's web app, and both are gone. The document's
  types leave `xynolog.types` with them: `DiscoveryDocument`, `DiscoveryState`,
  `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so
  does `ClientDiscoveryAbsent`, the table of those reasons. What a launcher
  manages is its control API's to say, in a `KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317):
  `ServiceRole.Browser` and `SettingsPathParamsDocument.Browser`, and its stack
  document's types, `Browser` and `BrowserSpec`. A launcher released before
  this still names the role in its status, so a program that reads one moves
  with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): `ArchivistRoute.GetResourceJsonLd` and
  `ServiceTexts.archivistMessagesHttpJsonldNotFound`. A resource's own address
  gives its description to who asks for `application/ld+json`.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `AnchoredTextEntry` and the other types of an entry, its
  stamp and its write; the reason `Unknown` for a text's absence; the channels
  `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfsAtOnce` and
  `anchoredTextDir` of the services' settings; the functions of `ServiceTexts`
  for what is gone; and the span
  `content.get_anchored_text`.

### Fixed

- An answer that is not its declared body fails with the status it came with. Its
  `TransportError` had none, as a request that nothing answered has.
- A reader of `HttpTransport.state` is told each time the stream opens again.
  When a stream dropped while its replacement was opening, and the replacement
  opened before the reader looked, the reader was told nothing. It is now told
  `Open` again, without the states between.

## 0.8.4

### Added

- `xynolog.bus.said`: what every SDK says of a `Fault`, in the words of
  Protocol's `client/fault-words.json`, as an extension function. It was
  internal. A service can refuse its settings document in the words a
  transport refuses an answer in.
- `xynolog.protocoldata.ProtocolData`: Protocol's printed tree, read from
  the root a test names. Each of Protocol's tables reads, strictly, as
  `xynolog.types`' type of it where the SDK has one, else as a type of
  `xynolog.protocoldata`'s own written from the table's model, each oneOf a
  sealed interface with a case for each member. `schema(root, id)` reads a
  schema by its `$id`; `openapi`, `archivistOpenapi`, `sdkSuite` and
  `workerSuite` read the OpenAPI documents and the conformance corpus's
  suites as their JSON; `TABLES` and `SCHEMA_IDS` list what it has. A file
  missing from the tree, or one that does not read as its type, throws.
  This SDK's tests read Protocol through it alone, and a product's tests
  can too.
- `xynolog.librarian.deriveViews`: the flat views of a knowledge graph's main
  resource, read off a `KnowledgeGraph` as the generated
  `KnowledgeGraphViews`: its `connections`, its `citedBy` and `citedByCount`,
  and the `siblingEntityTypes` of the annotations on it but the focal one.
  Each connection's and citer's `resourceId` is a `ResourceId`, so it throws
  `InvalidIdentifier` on a citer or a connection's target that is no
  resource's id. Protocol's `librarian/derive-views-cases.json` holds it.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `xynolog.types.ConformanceHeldJob`, with its `description` of either verb:
  the job a worker driver's claimed line reports (protocol#184), every member of
  `HeldJobRecord` and the held job's `description`.

### Changed

- **Breaking:** Protocol 330d400 (protocol#263): a knowledge base's DID has one
  spelling, and `KbDid` refuses every other. A part of its domain is ASCII
  letters, digits, `.`, `-` and `_`, written as themselves, and any other
  character percent-encoded in upper case, but for `~`, which it never holds;
  and none is empty, `.` or `..`. So `did:web:localhost%3a4000`,
  `did:web:example.org:%72esearch` and `did:web:bücher.example`, which it took,
  it refuses. The `domain` a project file states, `roots init` is given and a
  knowledge base's identity holds is held to the same rule.
- **Breaking:** Protocol 870ead1 (protocol#196): a knowledge base's DID is a
  kind of id. `xynolog.identity.kbDid` returns a `xynolog.identifiers.KbDid`, the
  type `LibrarianHealth`, `SmelterHealth` and `WeaverHealth` take for `kb`, where
  it returned a `UserId`. Its constructor throws `InvalidIdentifier` for text
  that is not `did:web:` and a domain; `xynolog.types.KbDid`, which held any
  text, is gone. `ConnectionIdentity.did` is a `KbDid`. At Protocol d4dc079
  (protocol#198), so are `NewKnowledgeBase.did`, `KnowledgeBase.did`,
  `Expected.did`, `DiscoveredKB.did`, the `did` of `CodespaceRoot`, `LocalRoot`
  and `KnowledgeBaseStatus`, `expectedDid` in
  `BeginAuthorizationOptions`, `SignedIn` and `PendingAuthorization`,
  `KbReadVerdictConflict.observedDid`, and `KbIdentityConflict.expectedDid`
  and `observedDid`, where each was a `String`.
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
  `xynolog.protocoldata.BusRegistryTable` gains `mayEmit`,
  `ProtocolData.annotationsRegionCases` reads the new table, and
  `xynolog.services.ServiceTexts` gains `gatewayMessagesMessagesNotEmitted`
  and `gatewayMessagesMessagesEmitForbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- **Breaking:** `jsonOf`, the reader of every
  response body, stored value, token's claims, issuer's answer and discovery
  document, refuses as no JSON a text holding, anywhere and whether or not a
  schema names its member, a number past the greatest finite double
  (`1e400`, `-1e400`, an integer of 400 digits, `1e9223372036854775808`), or
  a string holding a raw character below U+0020, in a value or a member's
  name; kotlinx's reader took each. So a response's body holding one is the
  transport's `malformed`, where one held in a member its type does not name
  was dropped and a raw control was read as the string; the kept cache keeps
  nothing, where it skipped the entry holding the number and kept the rest,
  and kept a raw control; a token whose claims hold either has no claims, so
  no `exp`, where one beside its `exp` was read past; an issuer's answer
  holding either states nothing, where `expires_in` past the double was no
  lifetime and the rest was read; a discovery document holding either is
  `NotJson`, where one holding the number was `Invalid` and one holding a
  raw control was read; and the sign-in store's file holding a
  raw control is no document, as one holding such a number already was. The
  stream refuses a line holding a raw control as no JSON, `malformed` with no
  member, told to the failure report, where it delivered the frame; a number
  past the double on the stream is still its frame's fault at the member
  that holds it. A string holding U+007F, or `\u0001` escaped, is read as
  before. The greatest finite double (`1.7976931348623157e308`) is a number.
- **Breaking:** an annotation's id refuses a body holding a whole number
  past 2^53 (9007199254740992) in magnitude, at the exact value it is given
  and whether or not a double holds it (`9007199254740993`,
  `9007199254740994`, 2^63, `1e21`, the double `9.007199254740994E15`): no
  id is derived, and it throws `IllegalArgumentException`, as a number that
  is not whole does; it wrote the number's digits. One from -2^53 to 2^53 is
  its digits as before. The builders' bodies hold no number, so no builder
  meets the refusal. `xynolog.protocoldata.AnnotationsIdCasesCasesItem`, a
  case of Protocol's `annotations/id-cases.json`, is a sealed interface
  whose cases are `Derived`, a case with its `id`, and `Refused`, one whose
  body is refused. `ProtocolData`'s typed loaders read a whole number
  written with a fraction or an exponent (`9007199254740993.0`,
  `9.007199254740993e15`), which a `Long` holds and its double does not, as
  that integer, where they held the literal as written and `Table.written`
  wrote it back as the double nearest it; no other value of Protocol's
  tables changes.
- Protocol 88fd682 (protocol#221): an account has one token in a process.
  `AgentToken` renews its token, on its schedule and when the gateway
  refuses it, by naming the one it holds to its `ServiceToken`, which grants
  another only while that token is the one it holds, and otherwise gives the
  one held, once any grant under way has ended; the agent had a grant made
  each time. So one grant serves the agent and any other user of its
  `ServiceToken`: an agent and a client asking that `ServiceToken` for
  `authorization()` sign in on one grant, and a token that falls due is
  renewed for both by one, as Protocol's clock cases `sharedAccountToken`
  and `refusedAccountToken`, which `ClockCasesTest` runs, hold. No signature
  changes.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Neo4jUri` is new: the type of `Neo4jGraphConfig`'s `uri` and of a knowledge
  base's external graph store's, each a string before. `NeptuneGraphConfig`
  and `GraphConfig`'s Neptune variant are gone, and Protocol's graph codec
  cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `ProtocolData.graphStoreCases` reads
  Protocol's new `graph/store-cases.json`, what a graph store answers after a
  history of writes, as `GraphStoreCasesTable`. No SDK reaches a graph store,
  so the SDK runs none of its cases. protocol#223 and protocol#224 change
  nothing the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `WorkerMessages.factory` is new, of
  `WorkerMessagesFactoryItem`: the refusals of the factory that makes an
  engine's client. So are `WorkerMessages.said`, of `WorkerMessagesSaidItem`,
  and `WorkerMessages.stopDetails`, of `WorkerMessagesStopDetailsItem`: the
  words an Anthropic refusal's `{said}` and a withheld answer's `{why}` are
  made of. `ServiceTables.LIBRARIAN_MESSAGES`, a `LibrarianMessages`, holds
  the words of the Librarian's refusals to start.
  `ServiceTables.INFERENCE_PROVIDER_KEYS`, an `InferenceProviderKeys`, says of
  each provider, by its name, whether it takes a key (`always`, `where-set` or
  `never`) and what it is called, each an
  `InferenceProviderKeysProvidersValue` whose `key` is an
  `InferenceProviderKeysProvidersValueKey` and whose `called` is a text.
  `ProtocolData.librarianMessages` and `ProtocolData.inferenceProviderKeys`
  read the two tables from Protocol's tree. `ServiceTexts` gains a function
  for each new text: the factory's, such as
  `workerMessagesFactoryKeyRequired(called)`; the Librarian's own refusals to
  start, `librarianMessagesBoot*`; the Worker's
  `workerMessagesBootApiKeyUnnamed`, `workerMessagesBootCatalogueRefused` and
  `workerMessagesBootProviderUnmade`; `workerMessagesErrorsNoCeilings`,
  `workerMessagesErrorsAnthropicLimitsUnanswered` and
  `workerMessagesDetailsNotAnObject`; `workerMessagesSaidAnthropic`,
  `workerMessagesStopDetailsCategory` and
  `workerMessagesStopDetailsExplanation`; and the fields of the inference
  drivers' and limits answers' logged rows. The doc comments of
  `InferenceLimits`, `InferenceProvider`, a generation's `temperature` and
  each engine's `apiKeyEnv` say more, as Protocol does. protocol#227 and
  protocol#229 leave `Neo4jUri`'s pattern as it was, and its doc comment says
  why no `bolt+ssc://` is reached.
- Protocol a8f430c (protocol#232, protocol#233): the Weaver's refusal to start
  without a service account and the messages it logs that a reader relies on
  are rows, and so are the words every SDK says a value's first fault in.
  `ServiceTables.WEAVER_MESSAGES`, a `WeaverMessages`, holds the Weaver's, and
  `ProtocolData.weaverMessages` reads it from Protocol's tree. `ServiceTexts`
  gains a function for each placeholder of a logged field,
  `weaverMessagesLogged*`, such as
  `weaverMessagesLoggedRebuildMalformedFieldsError(fault)`. What the SDK says
  of the first fault of a value it refuses is generated from Protocol's new
  `client/fault-words.json`, word for word what it was. The SDK types no table
  of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `gather.referencedBy` takes filters, a `ReferencedByFilters` of
  `motivation`, `offset` and `limit`, after the resource, and none where it is
  left out, and answers a `Cached<GetReferencedByResponse>`, where it answered
  the list of them all. A page has 50 of them where no limit is stated, and 100
  at most, and its `total` counts them all. The live query is kept per resource
  and filters, and an event that asks again for what refers to a resource asks
  again for each page of it held. The `browse_related` tool takes `limit` and
  `offset`, and answers `total`, `offset` and `limit` beside its page. A
  `GatheredContext` states the most nodes, edges, related texts, similar
  passages, suggested references and entity types it holds: one with more is
  refused as malformed, as is any object with more members than its schema's
  `maxProperties`, which the SDK now reads.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `ServiceTexts` gains a function for each new
  text: its three errors, such as `workerMessagesErrorsPdfUncompiled(said)`,
  what is said of a compile that was ended, and the fields of its logged rows.
  The worker's prompt cases hold a prompt that asks again for a PDF whose
  source did not compile, with what it hands back (`WorkerPromptCasesRepair`).
  The `count` element of `worker/answer-formats.json` states no `minimum` and
  no `maximum`. The doc comments of the worker's messages say more, as Protocol
  does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `LibrarianMessages` gains `logged`, and
  `ServiceTexts` a function for each text a row fills, such as
  `librarianMessagesLoggedTextScoresFieldsResources(resources)`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `serviceEnvironmentBootRefusalsRefusalsInvalid` of `ServiceTexts` writes that
  line, and its last parameter is `fault`, where it was `members`: the
  document's first fault in the words of Protocol's `client/fault-words.json`,
  in place of a line for each way the document is not its schema's. A call that
  gives its arguments by position still compiles, and says the wrong thing
  until it is given the fault. The functions that wrote those lines are gone:
  `serviceEnvironmentBootRefusalsMembersMissing`,
  `serviceEnvironmentBootRefusalsMembersUndeclared`,
  `serviceEnvironmentBootRefusalsMembersOther`, `workerMessagesReasonsMissing`
  and `workerMessagesReasonsOther`. So are `workerMessagesBootInvalid` and
  `librarianMessagesBootInvalid`:
  `serviceEnvironmentBootRefusalsRefusalsInvalid` writes a Worker's refusal,
  given `worker` and `WorkerConfig`, and a Librarian's, given `librarian` and
  `LibrarianConfig`. The types `ServiceEnvironmentBootRefusalsMembersItem` and
  `WorkerMessagesReasonsItem` are gone with `members` of
  `ServiceEnvironmentBootRefusals` and `reasons` of `WorkerMessages`. The table
  of the shared refusals lists the Smelter among its `services`, and the
  Weaver's `boot` has the rows `unnamed`, `unreadable`, `not-json`, `invalid`
  and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `ServiceTexts` gains a function for each
  text a row fills, such as `workerMessagesLoggedClaimDeclinedFieldsDomain`.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `ServiceTexts`, `workerMessagesErrorsRefused` is the
  error of a generation a provider refused, given what the provider is called,
  the status and the message, in place of `workerMessagesErrorsOllamaRefused`,
  `workerMessagesErrorsAnthropicRefused` and `workerMessagesSaidAnthropic`.
  `workerMessagesErrorsLimitsRefused`, `workerMessagesErrorsLimitsUnanswered`
  and `workerMessagesErrorsLimitsUnstated` are the errors of learning a model's
  limits, given what was asked, such as `workerMessagesSaidLimitsFromOllama`,
  in place of `workerMessagesErrorsOllamaLimitsRefused`,
  `workerMessagesErrorsAnthropicLimitsRefused`,
  `workerMessagesErrorsAnthropicLimitsUnanswered`,
  `workerMessagesErrorsNoContextLength` and `workerMessagesErrorsNoCeilings`.
  `workerMessagesErrorsWithheld` takes `reason`, the provider's word for why,
  before `why`, and `workerMessagesLoggedWithheldFieldsStopReason` takes it
  too, where it took nothing. The functions of the log lines of a generation
  asked for and answered no longer name Anthropic, so
  `workerMessagesLoggedAnthropicAskedFieldsModel` is
  `workerMessagesLoggedAskedFieldsModel`, and those of a refused one are named
  `workerMessagesLoggedGenerationRefusedFieldsStatus` and the like, where they
  were named `workerMessagesLoggedOllamaRefusedFieldsStatus`. The keys of
  `providers` in `InferenceProviderKeys` are each an inference provider, a
  string before.
- Protocol ce5d8f8 (protocol#245): `ProtocolData.inferenceDriverCases` reads
  Protocol's new `inference/driver-cases.json`, what a driver of Google, OpenAI
  or Together sends and how it reads each answer, as
  `InferenceDriverCasesTable`. No SDK calls a provider, so the SDK runs none of
  its cases. `ServiceTelemetryTelemetryMetricsItem` gains `unit`, what a
  metric's values are in.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. The `job` rule of
  `xynolog.Tables.RETRY_RULES` lists the status. Nothing the SDK does asks that
  rule.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `LibrarianHealth` requires `stream`, `stores` and
  `models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `LibrarianStoreAsked` and
  `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256):
  `ServiceTexts.librarianMessagesBootSchemaUnheld` is a Librarian's refusal to
  start with a model that holds no reply to a schema.
  `ServiceTables.LIBRARIAN_PLACES` is `librarian/places.json`, how many
  requests of a channel it answers at once and how many wait, and
  `ServiceTexts.librarianMessagesFailuresBusy` is what it says to one more. The
  other messages it logs of its own have a function for each text they fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `ProtocolData.identifiersLinkCases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as
  `IdentifiersLinkCasesTable`. The SDK writes and reads no link yet, so it runs
  none of its cases.
- Protocol 1e7bd6e (protocol#257): `InferenceLimits.contextTokens` is the most
  input a model takes, which is its window but for a model of OpenAI's or
  Together's that the model catalogue says reads less.
  `InferenceDriverCasesModelsValue` gains `maxInputTokens`, the most input a
  case's model reads, where the case states it.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- A held job sends everything in its own trace, whatever span the code that
  sends is in (WORKER-CONTRACT T1): `start`, `progress`, `checkpoint`,
  `commit` and the question an unacknowledged commit asks, `complete`,
  `fail` and `cancel`. A span current of the job's trace is kept, so a
  worker's own spans for the job still nest what is sent; with a span of
  another trace current, or none, what is sent continues the job's `trace`.
  Each was sent in whatever trace its caller was in, and a stop's or a
  close's failure always continued `trace`, dropping the worker's span. The
  worker conformance driver runs `start`, `progress`, `checkpoint`, `commit`,
  `complete`, `fail` and `cancel` given `continuing` in a span `elsewhere`
  of that trace context, and not in its span for the job.

## 0.8.3

### Added

- `xynolog.SchemaTexts`: the texts a service or the launcher validates
  against, each JSON as Protocol states it. `GATEWAY_OPENAPI` and
  `ARCHIVIST_OPENAPI` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `SERVICE_SCHEMAS` is the component schemas and the
  services' own, as JSON Schema draft 7. `CONTROL_SCHEMAS` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `STACK_SCHEMAS` is the same for a stack document, and
  `STACK_KIND_SCHEMAS` gives the `$id` of each kind's schema, with the project
  file's by its title.
- `xynolog.control`: a method's `paramsSchema` and `resultSchema`, and a
  notification's `paramsSchema`, the `$id` of each schema it is read against.
  `ControlMethods.ERROR_DATA_SCHEMA` is the error data's.
- `xynolog.services.ArchivistWaits.CONNECT_SECONDS` and `READ_SECONDS`: how
  long a caller waits for the Archivist, its document's `x-xynolog-limits`.
- `xynolog.McpTools.TOOLS`: every tool `xynolog mcp` serves, in the order
  `tools/list` gives them, each a `xynolog.McpTool` with its name, title and
  description, the client methods it calls, its `readOnlyHint` and
  `destructiveHint`, and its input schema and output schema (null where it
  answers in text alone), each JSON whose references name its own `$defs`.
  The type of Protocol's `mcp/tools.json`, the table they are derived from, is
  `xynolog.types.McpTools`.
- `xynolog.channels.CHANNEL_SCHEMAS`: each channel, by its name, and the
  component schema the gateway validates a payload emitted on it against, `null`
  where it validates none, for every channel of Protocol's `bus/registry.json`.

## 0.8.2

### Added

- `xynolog.errors.CODE_VOCABULARIES`, each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `Tables.CONTROL_SERVICE_GROUPS`, Protocol's `control/service-groups.json`:
  the group each service role is in, as `xynolog status` shows them together
  and `--group` starts and stops them, each group's roles in the order status
  reads them.
- `Bus.answer(operation, asked, handle)`, the wire's `answer`, and
  `answerFuture` for Java: a service answers one request of an operation, as
  bus/answer-cases.json states. A request delivered as its channel's is handed
  to `handle` in the trace it was delivered in, and what it answers with is
  sent on the result channel. A `CommandFailure` it throws is sent on the
  failure channel as its `error` is, and any other exception as a
  `CommandError` with that exception's message and nothing else. A failure
  states again what the operation's `failureNames` name, as the request states
  it. A refusal is never handed to `handle`: it is answered on the failure
  channel with its first fault when it carries a correlation id and states
  what the failure names as the failure allows it, and otherwise not at all.
  What is sent carries the request's correlation id, and `answer` throws what
  its send throws.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `ServiceTables.LIBRARIAN_FOLLOWED`,
  `ServiceTables.SMELTER_APPLIED` and `ServiceTables.WEAVER_FOLDED`, and the
  messages more than one service logs are
  `ServiceTables.SERVICE_TELEMETRY_MESSAGES`. A confirmed knowledge base is
  logged from that shared row, so
  `ServiceTexts.serviceTelemetryMessagesLoggedConfirmedFieldsDomain` and its
  `did` beside it take the place of
  `workerMessagesLoggedConfirmedFieldsDomain` and its `did`. The logger's
  simple line states its {message}, so
  `ServiceTexts.serviceTelemetryLogLinesLoggerSimple` fills it.
- `xynolog.services.ServiceTexts`: a function for each text of the services'
  tables that is filled, beside `ServiceTables`. Each of the text's
  placeholders is a parameter, in the order they appear, and may be named:
  `ServiceTexts.archivistMessagesRefusalsUnassignedJob(channel = ..., jobId =
  ..., resourceId = ...)`. An event file's number is a `ULong`, written in
  the table's `digits`.
- The Librarian's answer formats (protocol#157),
  `ServiceTables.LIBRARIAN_ANSWER_FORMATS`, a `LibrarianAnswerFormats`, with
  the other tables the services keep to: the schema of one element a prompt
  asks a model for, by the prompt's name (`score`, `reference-suggestions`),
  as it is sent: the schema's body, without its `$schema` and `$id`.
- `xynolog.bus.heard(channel, carried)` is public, Protocol's `bus.heard`
  (protocol#156): what a typed read of `channel` gives for one thing its
  transport carried. A program that reads several channels as one stream, in
  the order they were delivered, reads each frame as its channel's with it.
  What names another channel throws `TransportError` (`Error`).
- `xynolog.telemetry.continuing` is public: an application runs its own work
  in a trace the SDK hands it, a frame's `trace` or a held job's. A span
  started in that work is a child of the carrier's span. It has two forms.
  `continuing(trace)` is a coroutine's context:
  `withContext(continuing(job.trace)) { ... }`. `continuing(trace) { ... }`
  runs work that does not suspend, and is Java's form:
  `TelemetryKt.continuing(job.getTrace(), () -> ...)`.
  The carrier is read as W3C trace context, whatever propagators the
  application's OpenTelemetry names, or none, as the SDK reads it. It is a
  `TraceCarrier?`. The carried span takes the place of the caller's in the
  caller's OpenTelemetry context, whose baggage and other values the work
  keeps. With no carrier, or one W3C trace context does not read, the work
  runs in the caller's context unchanged. Inside the SDK, a held job's work is
  layered onto the caller's context the same way, where it ran apart from it.
  The other SDKs offer the same: Go `Continuing`, Python `continuing`, Rust
  `continued`/`continuing`, TypeScript `withTraceparent`, Swift
  `continuing(_:_:)`, Haskell `inTrace`. The worker
  conformance driver opens its job span inside it, where it read the job's
  trace with the installed propagator. The conformance drivers' OpenTelemetry
  no longer installs W3C's propagators, which nothing needs.
- `HeldMarkJob.description` and `HeldYieldJob.description`: a held job's
  params as the worker read them, typed by its verb, `MarkJobParams` for a
  `mark` job and `GenerationJobParams` for a `yield` one, without what the
  dispatcher adds (protocol#148, WORKER-CONTRACT R3). They are the params the
  claim already read to decide whether the job is its type's, so whoever
  holds the job reads them there and never decodes `params` again.
- `ClientTiming` and `TransportTiming` are serializable, each member under
  the name of its entry of Protocol's `client/timing.json`, so that entries
  named as the table names them read as one.
- `xynolog.channels.PERSISTED_EVENT_PAYLOADS`: each event of the record, by
  its type, and the component schema of the payload it carries, generated
  from the bus registry, as the other SDKs offer a recorded event's payload
  by its channel.
- `xynolog.types.ByteStream`, Protocol's bytes read once as they arrive:
  `Events<ByteArray>`.
- `xynolog.types.JobEventKind`, Protocol's kinds of a delegation's event.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `xynolog.Tables`: the languages Xynolog supports, `LOCALES_REGISTRY`, read
  from protocol/specs/src/locales/registry.json as its schema's type,
  `LocalesRegistry`; `TABLES` holds it by its file.
- `xynolog.services.ServiceEnvironmentVariable`: every environment variable a
  Xynolog service reads, beside its configuration document, a constant of its
  name (`XYNOLOG_BUS_LOG`). The bus log reads its variable by it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- `xynolog.services.ServiceTables`: every table the services keep to, each
  read as its schema's type (`GatewayMessages`, `ServiceEnvironmentVariable`,
  `ArchivistLayout`, …, now in `xynolog.types`): the variables a service
  reads and its boot refusals, its telemetry and log lines, its messages,
  the jobs' budgets and storage, the bounds of the bus's replies, the
  embedding requests, the worker's answer formats, the gateway's media token
  and response headers, the Archivist's layout and default entity types, and
  the rest; `SERVICE_TABLES` holds each by its file. And `ArchivistRoute`,
  each of the Archivist's HTTP operations.
- `xynolog.control`: the launcher's control API, `ControlMethods`, each of
  its methods and notifications with the serializers of what each carries,
  whether it runs alone and what it sends, and the
  `xynolog.types.ControlSender` that sends a notification.
- `xynolog.errors.ControlErrorCode`, the control API's codes.
- `CONTROL_RPC_*`, each code of `control/rpc-codes.json`, and
  `controlRpcCodeOf(code)` and `controlCodeRetryable(code)`: the JSON-RPC code
  each control error code is answered with, and whether a request it failed is
  worth sending again, generated from `control/rpc-codes.json` and
  `errors/codes.json`.
- `xynolog.discovery.DISCOVERY_URL_PATH`, where a launcher's discovery
  document is, generated from `client/surface.json`.
- `xynolog.types.jsonOf(text)`, the SDK's one reader of a JSON text, now
  public: a text that is no JSON, or holds a bare word such as `NaN`, is
  refused with a `SerializationException`. The conformance driver reads each
  line the harness sends with it, where it read the line with kotlinx's own
  reader.

### Changed

- **Breaking:** the SDK takes Protocol 716b8d1 (protocol#170). Every line,
  response body, stored value and token's claims it reads is read by one
  JSON reader, which refuses text holding a bare word anywhere (`NaN`,
  `Infinity`, `-Infinity`, `undefined`, any other) as no JSON, where
  kotlinx's reader took each for a literal. So `HttpTransport`'s stream
  refuses such a line as one that is no JSON, `malformed` with no member,
  told to the failure report, where it delivered the frame (and its typed
  reader refused it at `payload`); a token whose claims hold `"exp":NaN` or
  `"exp":Infinity` has no expiry, where `tokenExpiry` gave `NaN` or
  `Infinity`, and so has one whose `exp` is past the greatest double
  (`1e400`), where it gave `Infinity`; and a discovery document, a stored cache, bookmarks, session,
  registry entry or sign-in store, or a gateway's or issuer's body holding
  one reads as no JSON.
- The Required table reads a number as the double nearest its text, as it
  holds one to its bounds: an `integer` member is one whose double has no
  fractional part, and a value is one of a schema's `enum` when its double
  is. So `1e-400` in an `integer` member is 0, where it was refused as not
  whole.
- **Breaking:** every other reading of a number is the Required table's: the
  double nearest its text, whatever its exponent, and an integer one whose
  double has no fractional part, where each read one as the exact decimal
  its text spells or as a `Long`. So a stored cache's `version` or stamp written
  `0e9223372036854775808` is 0, where the document read as another
  version's; `jobMatchesFilter` takes `0e9223372036854775808` and
  `1e-9223372036854775809` for `0`, and `9007199254740993` for
  `9007199254740992`, where it compared the exact decimals, and a bare word
  a caller's own filter holds (`NaN`) matches nothing, itself included,
  where it matched itself; an annotation's id writes
  `0e9223372036854775808`, exactly 0, as `0`, where it threw
  `NumberFormatException`; a
  constant member (an anchored-text entry's `v`, a discovery document's
  `version`) and a union's integer literal read `3.0` and `3e0` as 3, where
  they refused them; a union with an integer member (`RequestId`) reads
  `1e0` and `0e9223372036854775808` as it, where it was none of its members;
  and a discovery document whose `version` is `2.0` is of an unsupported
  version, where it was invalid. A stored stamp is written by the number
  rule.
- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord.service` and `LogsFollowResult.services` hold them.
- **Breaking:** a `Binary` is read from and written as the standard base64 of
  its bytes, padded, as Protocol's `json/binary-cases.json` states, which every
  SDK runs, where it was written as an array of numbers.
- The gateway's headers are two groups, those its operations are asked with and
  those they answer with, which the HTTP transport names.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  `HttpTransport`'s stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `malformed` at the member that holds
  it, where it delivered the frame with the number kept as its text, read
  as `Infinity` by `toDouble`. The member is named as any fault's is, an
  array adding no step (`payload.items.share`). A fault of the frame's own
  is found first, and of two such numbers the first the line holds. The
  `Refused` goes to the channel's readers with its `FrameRefusal` carrying
  no `payload`, as does any refusal of a frame whose payload holds such a
  number, and a request awaiting the frame's correlation id fails at once.
  `1.7976931348623157e308` is delivered.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an
  `attempt`, a page, a format version, a sequence number or a `limit` below
  1; a `RequestId` below -(2^53 - 1). `ConformanceFailure.status` and
  `ConformanceStepWire.status` are `HttpStatus?`, where they were `Long?`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- **Breaking:** the SDK takes protocol#151, under which a conformance case's
  `telemetry` is `recorded` or `dropped`, where it was `true`, and a
  conformance driver's `frame` line carries the trace the frame was delivered
  in. The generated type of a case's `telemetry` holds the two, and that of
  the frame line gains `trace`. The wire driver writes that trace, the
  frame's `trace`. The conformance drivers read `OTEL_TRACES_SAMPLER`, which
  OpenTelemetry's builder does not: `always_off` drops every span, unset
  leaves OpenTelemetry's sampler, and any other value stops the driver.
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
- **Breaking:** every request to the gateway, an emit among them, carries
  the `traceparent` and `tracestate` of the trace it is made in written as
  W3C trace context, whatever propagators the process's OpenTelemetry names,
  or none (EVENT-BUS § Trace context on a relayed frame), where it carried
  what the installed propagators wrote: nothing with none named. Headers
  other propagators write, `baggage` among them, no longer travel to the
  gateway, which reads W3C trace context alone. A `FaultyTransport`'s
  `emitted` frames, and the bus log's `trace=`, state the trace the same
  way. A carried trace was already read as W3C trace context.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: the enum
  `ConformanceStepBackendTurnedAwayRefused` is the member where
  `ConformanceStepBackendTurnedAway.Text` held a `String`.
- The bus log writes each line from the `bus` of Protocol's
  `service-telemetry/log-lines.json`, where the SDK spelled ` scope=`,
  ` cid=` and ` trace=` by hand: its head the table's `line`, its parts the
  table's `parts`, in their order, each cut to the table's `characters`, and
  the `LINGER` line's `lingerNote`. The operation a line names is the
  generated `BusOp`, which replaces the hand-written `Logged`, and each part
  the generated `BusPart`. Every line is as it was.
- A service account's client secret form posts the grant the generated
  `ClientSecretFormGrantType.ClientCredentials` names, where it spelled
  `client_credentials` by hand.
- `XynologBrowser` follows what another context writes to its storage, as
  protocol#140 states it (`session/registry-cases.json`, `writtenElsewhere`):
  it holds the knowledge bases the storage holds, writing none of them back;
  when the active one is removed elsewhere it activates the first left, or
  none; when the active one's sign-in is deleted elsewhere its session ends
  and it stays active with none; and when a sign-in is stored elsewhere for
  the active one while it holds no session, it brings one up. Another
  context's `activeKey`, and the sign-ins of knowledge bases not active,
  change nothing it holds. What is open and what was last viewed, written
  elsewhere as text that does not read as what the key keeps, leave what it
  holds as it is, where before they emptied it. It followed only what is
  open and last viewed. `sessionActivating` is true from the moment the
  registry is made with an active knowledge base, not from when its first
  activation begins to run.
- A kind of id's rule reads `\S` from the table's white space, ECMA-262's,
  generated where it called a hand-written list that leaned on the JVM's
  Unicode version.
- The corpus walk reads each payload as the bus reads what it receives:
  through the table, a stamp the schema does not name left out. The failure
  whose code no client knows (`failure-codes.json`, `not-invented-yet`) is
  read without its code, as every SDK's typed reader reads it and OCaml's
  walk holds, where the walk listed it as a payload the type refuses.
- `Bookmarks`' KDoc and the README say how Java reads the places a
  `Bookmarks` keeps: `load` gives the value class `LastEventIds`, so Java
  can neither call it through the interface nor implement it. Java hands an
  `HttpTransport` a `CoupledBookmarks`, and reads them through
  `CoupledBookmarks.load`.
- **Breaking:** a member that counts things is a `Long`, where it was a
  `Double`, as protocol#144 makes each a bounded integer:
  `GetAnnotationsResponse.total`, `GetAnnotationHistoryResponse.total`,
  `GetEventsResponse.total`, `ListResourcesResponse`'s `total`, `offset`
  and `limit`, `InferenceLimits`' `contextTokens` and `maxOutputTokens`, and
  `GenerationJobRequest`'s and `GenerationJobParams`' `maxTokens`, their
  builders' parameters with them. Each is written as a JSON integer (`0`,
  never `0.0`), and one read with a fractional part, or below its least (a
  `limit` of 0), is refused as malformed. A followed generation's stall
  deadline is counted from `maxTokens` in whole tokens. The corpus walk
  holds each such member written back to the same JSON integer it was read
  as.
- **Breaking:** a `number` member is written as ECMA-262's Number::toString
  writes its double, as RFC 8785 writes a number and as protocol#153 states
  it for every implementation (`json/number-cases.json`): a whole number
  below 10^21 in magnitude as its digits (`3`, not `3.0`;
  `9007199254740992`, not `9.007199254740992E15`), one of at least 10^-6
  below 10^21 as a decimal (`0.0005`, not `5.0E-4`; `12345678.5`, not
  `1.23456785E7`), any other with a lower-case, signed exponent (`1e+21`,
  not `1.0E21`; `1e-7`, not `1.0E-7`; `5e-324`, not `4.9E-324`), each in the
  fewest digits that read back as the double, and `-0.0` as `0`. It is read
  as the double nearest its text, so `9007199254740993` is written
  `9007199254740992`. A generated type holds each `number` as
  `xynolog.types.WireNumber`, a `Double` whose serializer writes it so:
  alone, left out, in a list, or as a union's member. Its Kotlin and Java
  type is still `Double`. The tests compare JSON as it is written, so a
  number written back other than as it was read fails them.
- **Breaking:** a number a payload carries without reading it is written by
  the same rule (protocol#154): a member of an open payload, a frame's
  payload sent on in an emit, an open object's other members, and every
  other `JsonPrimitive` the SDK writes. It was written as the `JsonPrimitive`
  held it: a carried `3.0` as `3.0`, `1E2` as `100.0`, `1e21` as `1.0E21`,
  and `9007199254740993` as its digits. Now they are `3`, `100`, `1e+21` and
  `9007199254740992`. The SDK writes all its JSON, on the wire and off it,
  through one writer that writes every number so. The bus log shows a
  payload's numbers by it, where it showed them as read; the sign-in store
  wrote them so already, and now does through the same writer.
- **Breaking:** the client's namespaces are the interfaces Protocol's
  `client/surface.json` states, generated: `xynolog.namespaces.BrowseNamespace`
  and the rest are interfaces, and the classes behind them, which the
  client's properties give, are `BrowseNamespaceImpl` and the rest. Java calls
  the classes, whose members take ids as Java holds them (`@JvmExposeBoxed`,
  which an interface's member cannot carry). A parameter a caller need not
  give is nullable, `null` by default on the interface; an implementation
  cannot add `@JvmOverloads` to it, so Java passes `null` for one it leaves
  out: `getBrowse().resources(null)`, `getBrowse().click(annotationId, null)`,
  `getMatch().resources(search, null)`, `getMatch().search(…, null)`,
  `getGather().annotation(…, null)`, `getGather().resourceFuture(…, null)`,
  `getJob().pollUntilCompleteFuture(jobId, null, null)`,
  `getBeckon().attentionFuture(resourceId, null)` and
  `getYield().delegate(params, null)`. Each parameter is named as the table
  names it: `frame.addEntityType(type)` and `addEntityTypes(types)`; `input`
  for `mark.annotation`, `mark.submit`, `mark.reportDeleteError`,
  `bind.initiate`, `bind.reportBodyError` and `match.requestSearch`; and
  `browse.files(dirPath, sort)`, both nullable, as `filesFuture`'s are.
- **Breaking:** each error stream is typed to what it carries. A
  transport's `failures()` is `Events<TransportError>`, and
  `FaultyTransport.fail` takes a `TransportError`. A session's `errors()` is
  `Events<SessionSaid>`, a new sealed interface that `SessionError` and
  `TransportError` implement. The mark and yield state units' `failure` is
  `Watched<DelegationFailure?>`, a new sealed interface that `JobError`,
  `BusRequestError` and `TransportError` implement, with the
  `DelegationFailureCode` each carries as its `reason`.
- **Breaking:** the testing kit builds no default timing record: it takes
  the caller's, as the client and its sessions do. `TestClient` takes its
  `ClientTiming` first, with no default; `TestSessionOptions` takes its
  `client` and a `TransportTiming`, both required, ahead of `kb`; and
  `ScriptedSessions` takes a `ClientTiming` and a `TransportTiming` ahead of
  `answer`, for the clients and the sessions it builds. The census now holds
  the testing module to making neither record.
- A `FaultyTransport`'s `emitted` frames carry the trace each emit was made
  in, as a gateway stamps the trace its request's headers carry, and the
  frame it echoes to its stream carries it too: a test reads which trace a
  worker said a `job:fail` in.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. The claims fail
  it at once with `job:fail`, as deterministic, with "the params of a
  `<jobType>` job are not `<schema>`'s: " and the first fault as its error.
  They send no `job:start`, hand the job to no one, and claim again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `annotationId` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** a component schema whose value is a text, a number, a list
  or a map is a value class, no longer a `typealias` of what it holds:
  `AccessToken`, `ContentFormat`, `CursorsPath`, `EnginesWithLimits`,
  `EphemeralEventId`, `HttpStatus`, `Image`, `KbDid`, `LastEventIds`,
  `PersistedEventId`, `ReplyEventId` and `RunInstance`. One whose value is
  bytes, `Binary`, is a class that compares its bytes by what they hold. Each holds its value as `value`, is made from it
  (`AccessToken(text)`), and is written and read as that value. Each is held
  as its own schema, where it was held only as its kind: a `StoragePersister`
  of one holds a stored value to that schema, so an empty `AccessToken`, or
  an `HttpStatus` below 100, is an entry the cache never kept. Java reads a
  property or builder argument of a value class boxed, as it reads a kind of
  id, and makes a data class that holds one through its `builder`
  (`StoredSession.builder(new AccessToken(...), ...)`), since its constructor
  takes the value class. `Bookmarks.load` gives a `LastEventIds`: Java reads it from
  `CoupledBookmarks.load`, and can no longer implement `Bookmarks`.
- **Breaking:** every request waits the timing its caller resolved. The 11
  rows of `client/timing.json` a caller may set (`busRequestTimeoutMs`,
  `invalidationWindowMs`, `jobSilenceMs`, `jobStatusPollMs`, `emitRetry`,
  `httpRequestTimeoutMs`, `streamOpenTimeoutMs`, `reconnectMs`, `lingerMs`,
  `seenEventIdsCount`, `lazyRemoveMs`) have no constant in `Timings`: the
  default record, `ClientTiming()` or `TransportTiming()`, is their one
  value. The record is required, with no default, wherever it is taken:
  `XynologClient` and `HttpTransport`; `Bus`, which takes a `ClientTiming`;
  `sessionFromKept`, `sessionFromKeptFuture` and `HttpSessionFactory`, which
  take both, ahead of `http`; `signInDevice`, `signOut`, `renewKept`,
  `beginAuthorization`, `completeAuthorization`, `beginSignIn`,
  `ServiceToken`, `AgentToken` and `httpDiscovery`, which take a
  `TransportTiming`; and `completeSignIn` and `describeConnection`, which
  take both; each `Future` form too. The library makes no record of its own,
  and a census test holds it to that. So a caller's `httpRequestTimeoutMs`
  now bounds every request Protocol says it bounds, where these waited the
  table's 30 s: issuer discovery, every grant (code, refresh, device),
  revocation, a service token's discovery and grant, an agent's and a
  session's "who a token is", a launcher discovery read, and the
  description asked for after a sign-in; and a kept session's renewal
  backoff steps from the session's `reconnectMs`. An error that names a
  deadline names the one that applied, in milliseconds.
- **Breaking:** a `Bus` holds its client's `busRequestTimeoutMs`:
  `request`'s `timeoutMs`, and `requestFuture`'s, left out, is that value,
  where it was the table's. `client.wire` is made with the client's record,
  and a worker's claims ask over it. The free `request` takes its
  `timeoutMs` with no default.
- **Breaking:** `CacheState` and `JobEvent` are generated from Protocol's
  `client/types/CacheState.json` and `client/types/JobEvent.json` as
  `xynolog.types.CacheState` and `xynolog.types.JobEvent`.
  `xynolog.cache.CacheState` is gone, and so are `xynolog.JobEvent`,
  `JobCreated`, `JobProgressed`, `JobAttemptFailed`, `JobRefused`,
  `JobCompleted` and `RefusedFrame`: a job's events are `JobEvent.Created`,
  `JobEvent.Progress`, `JobEvent.Failed`, `JobEvent.Refused`, whose `data` is a
  `JobEventRefusedData`, and `JobEvent.Complete`. `JobEvent` is
  `@Serializable`. A state's `status` and an event's `kind` are extension
  properties (`xynolog.cache.status`, `xynolog.kind`), which Java reads as
  `CacheStateKt.getStatus` and `DelegationKt.getKind`. Their own census is
  gone.
- **Breaking:** `xynolog.transport.ContentStream` is gone.
  `getBinaryStream` and `browse.resourceRepresentationStream` give a
  `xynolog.types.ResourceRepresentationStream`, generated from Protocol's
  `client/types/ResourceRepresentationStream.json`: its `stream` is the bytes,
  a `ByteStream` (Java reads it through `getStream().asPublisher()`), and its
  `contentType` their media type.
- A key credential's grant states its `grant_type` as the generated
  `ClientSecretFormGrantType`, as the secret's form does, where it wrote the
  value by hand.
- The conformance drivers write each line as a generated
  `ConformanceDriverLine` and each failure they report as a
  `ConformanceFailure`, where they built their JSON by hand. `Say.of` is
  gone, and `Say.line` takes a `ConformanceDriverLine`.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  as `xynolog.types.SearchState`, `@Serializable`, with a `builder` for Java.
  `xynolog.state.SearchState` is gone. Its own census is gone.
- `JobEvent.kind` is a `JobEventKind`, where it was a `String`. Its `value`
  is the word it was.
- **Breaking:** `Delivered` is generated from Protocol's
  `client/types/Delivered.json` as `xynolog.types.Delivered`, `@Serializable`,
  with a `builder` for Java; `xynolog.transport.Delivered` is gone. A typed
  read gives a `Heard.Delivered` in its place, whose `frame` is the
  `Delivered`: Kotlin matches `is Heard.Delivered`, and Java
  `instanceof Heard.Delivered` and `getFrame()`. `Heard.status` is unchanged.
- **Breaking:** `StoragePersister` holds each stored value to the Required
  table before it decodes it, as Go's does: one with a fault there, such as
  a null where its schema allows only a text, is an entry the cache never
  kept, where the decoder read the null as absent. Its `value` is a type of
  `xynolog.types`, a kind of id, a list of one, or a text, a number or a
  boolean; any other is refused, with an `IllegalArgumentException`, as the
  persister is made.
- The sign-in store holds each entry to the Required table's `SignIn`, as
  every SDK does: an entry with a fault as Protocol's `SignIn` states it, such
  as an empty access token (an `AccessToken` is at least one character), is no
  sign-in.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec.providers` is a
  `Map<InferenceProvider, Provider>`, and `ServiceTelemetryTelemetry.sdk` is
  keyed by `ServiceTelemetryTelemetrySpansItemServicesItem`.
- Each `DiscoveryAbsentReason` entry says what it means, as
  `client/discovery-absent.json` says it.
- What `files`, gathering a resource's context, searching for a match, a
  session opened over a kept sign-in and a test session take for an option
  left out is generated from Protocol's `client/option-defaults.json`. The
  values are as they were.
- A value's first fault is read as `xynolog.types.Fault`, the type of
  Protocol's `client/types/Fault.json`, where the SDK held a copy of its own;
  what it says of a fault is unchanged.
- A frame refused is a `xynolog.transport.Refused`, `Heard` and `Carried`,
  that holds the refusal as `xynolog.types.FrameRefusal`, the type of
  Protocol's `client/types/FrameRefusal.json`, where `xynolog.transport`
  declared a `FrameRefusal` of its own. Kotlin matches `is Refused` and reads
  `refusal.member`; Java reads `getRefusal().getMember()`. A refusal is made
  as `Refused(FrameRefusal(channel = …, member = …, reason = …))`, its
  payload, scope and correlation id named when it has them.
- A schema a `$ref` names at a place within a file is one type, named where
  that place is stated, wherever it is referred to: the Archivist layout's
  trees are all `ArchivistLayoutEventStreamTree`, every error vocabulary
  whose codes state only their docs is `ErrorsCodesJob`, the SDK's telemetry
  instruments are `ServiceTelemetryTelemetryMetricsItemInstrument`, and the
  rest. The type each reference was given of its own
  (`ArchivistLayoutViewTree`, `ErrorsCodesSession`, …) is gone.
- `PutBinaryRequest` is `xynolog.types.PutBinaryRequest`, the type of
  Protocol's `client/types/PutBinaryRequest.json`, where it was
  `xynolog.transport.PutBinaryRequest`: `yield.resource`,
  `ContentTransport.putBinary` and `xynolog.testing.PutBinary` take and hold
  it. It is `@Serializable` as every generated class is, and its constructor,
  `copy` and `componentN` take `language` before `entityTypes`. `entityTypes`
  is a `List<String>?` and `generator` a `OneOrMoreAgents?`, `null` by
  default, where they were a `List<String>` and a `List<Agent>` defaulting to
  empty. Java builds one by the generated
  `PutBinaryRequest.builder(name, file, format, storageUri)`, whose
  `entityTypes` takes a list or `null` and `generator` a `OneOrMoreAgents` or
  `null`. An upload sends `entityTypes` when it is present and not empty, as it
  sent it when not empty, and `generator` as the JSON of its value: what a
  `List<Agent>` sent, as an array, is sent of `OneOrMoreAgents.List` of it.
- A resource's bytes, read whole, are a `xynolog.types.ResourceRepresentation`,
  the type of Protocol's `client/types/ResourceRepresentation.json`, where they
  were `xynolog.transport.Content`: `browse.resourceRepresentation` and
  `ContentTransport.getBinary` answer one, and its bytes are its `data`, where
  they were `bytes`. Two are equal when their bytes are.
- `BrowseNamespace.engines()` is a `Cached<EnginesWithLimits>` of
  `xynolog.types.EngineWithLimits`, the types of Protocol's
  `client/types/EnginesWithLimits.json`, where it was of
  `xynolog.namespaces.EngineWithLimits`: an engine's `engine` and `jobs` are
  its own, where they were its `entry`'s.
- `Binary`, the type of Protocol's bytes held whole, is a `ByteArray`, where
  it was a `String`, and `ResourceUpload`'s `file` is one. A generated class
  that holds bytes compares and hashes them by what they hold.
- A retry budget is `xynolog.types.RetryBudget`, the type of Protocol's
  `client/RetryBudget.json`, where it was `xynolog.retry.RetryPolicy`:
  `TransportTiming.emitRetry` is one, and `retryWithBackoff` and
  `retryWithBackoffFuture` take one. Its `attempts` is a `Long`.
- `ResourceUpload.file` is a `Binary`, the type of Protocol's bytes held
  whole, which is a `String`.
- The keys a registry keeps what it keeps under (`KNOWLEDGE_BASES_KEY`,
  `ACTIVE_KEY`, `OPEN_RESOURCES_BY_KB_KEY`, `LAST_VIEWED_RESOURCE_BY_KB_KEY`,
  `PENDING_AUTHORIZATION_KEY`) are generated from Protocol's
  `session/stored.json`, and Java reads them from `StoredKeysKt`, where it
  read them from `StoredKt`.
- The version of a kept query's document is generated from
  `session/stored.json` too, where `Stored.kt` stated it.
- A member of one integer or boolean is a type of its own, as a member of
  one string already was: an object, read and written as that value, and
  the member's default (`ConformanceDriverLineReady.ready` is
  `ConformanceDriverLineReadyReady`). It was a `Long` or `Boolean` a caller
  passed, and a builder took.
- A union is decoded as the one member that admits a value, by what each
  member's schema states, where one whose members do not each state one
  value of a property was decoded as the first member, of those read from
  the value's kind of JSON, that fit. A value that no member admits, but
  that one member names by its kind and the values it states, is refused for
  what is wrong with it as that member; one that none names is refused.
- A stream's place, and each place the bookmarks keep, is an id
  `LastEventIds` holds in its scope, in place of an id held to
  `PersistedEventId` by that schema's name.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- So is one in what the SDK reads beside a request's answer: the emit reply,
  the job anchor, a 429's and an error's body, the stored session and
  knowledge bases, the pending sign-in, and open resources. Each takes the way
  it already had for what does not read.
- `GetAnnotationsResponse.motivation` is a `Motivation?`, absent when null,
  where it was a `Stated<Motivation>`, and carries Protocol's description of
  it; its builder's `motivation(null)` leaves it absent. Protocol no longer
  allows it to be null: a null for it is refused as malformed.
- The element of an answer format (`WorkerAnswerFormatsFormatsItem`'s
  `element`) carries Protocol's description of it.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- A schema of one integer, number or boolean is an alias of that type
  (`HttpStatus`), and a union reads a member that is a number or a boolean.
- `OpenResource` is `xynolog.types.OpenResource`, the type Protocol states, in
  place of `xynolog.registry.OpenResource`: its `order` is a `Long`, and Java
  makes one with its `builder`.
- What is kept of a sign-in is `xynolog.types.StoredSession`, in place of
  `xynolog.signin.HeldSignIn`.
- **Breaking:** a method takes the options Protocol states as one value, of
  Protocol's type: `browse.resources(BrowseResourcesRequest?)`,
  `match.resources(search, ResourceSearchFilters?)`,
  `match.search(…, MatchSearchOptions?)`, `gather.annotation(…,
  GatherAnnotationOptions?)`, `gather.resource(…, GatherResourceOptions?)`,
  `yield.createFromToken(CreateFromTokenOptions)`,
  `job.pollUntilComplete(jobId, JobPollOptions?, onStatus)` and
  `job.claim(ClaimOptions)`, and the gather state unit's two methods. One a
  caller may leave out is `null` when left out, and a member left out is
  what was taken before.
- A worker's vitals state its times as RFC 3339 text and its active job as
  `WorkerActiveJob`, as `WorkerEngineHealth` does, and
  `Claims.health(engine)` is that health. `xynolog.jobs.ActiveJob` is gone.
- A channel that carries nothing is typed `xynolog.types.EmptyObject`, in
  place of `xynolog.channels.Empty`.
- A discovery document is read as its schema states it: its versions are
  those `DiscoveryDocument` allows.
- A sign-in by a page redirect that is under way is
  `xynolog.types.PendingAuthorization`, the type Protocol states, in place of
  `xynolog.http.PendingAuthorization`, and its issuer is
  `xynolog.types.PendingAuthorizationIssuer`, in place of
  `xynolog.http.IssuerEndpoints`. Java makes each with its `builder`.
- What a worker's claims say is of the types Protocol states:
  `xynolog.types.ClaimRefusal`, `xynolog.types.WorkerVitals` and
  `xynolog.types.HeldJobStall`, in place of `xynolog.jobs.ClaimRefusal`,
  `xynolog.jobs.WorkerVitals` and `xynolog.jobs.HeldJobStall`. A stall's
  `heldSince` and `lastActivityAt` are RFC 3339 text, to the millisecond,
  where they were `Instant`s. Java makes each with its `builder`.
- A trace a frame was sent under is `xynolog.types.TraceCarrier`, the type
  Protocol states, in place of `xynolog.transport.TraceContext`: a `Frame`'s,
  a `Delivered`'s and a `HeldJob`'s `trace`.
- A held job's `jobId`, `jobType`, `resourceId`, `params`, `completedUnits`,
  `unitCursors`, `retryCount` and `maxRetries` are those of its `record`, the
  `xynolog.types.HeldJobRecord` its claim hands it: `HeldJob` is a
  `HeldJobRecordMembers`, generated from Protocol, and `record` is new.
- Where a knowledge base runs is `KbPlacement`, in place of
  `DiscoveredKBPlacement`, `RootPlacement`, `KnowledgeBaseStatusPlacement` and
  `TargetKind`; an engine's provider is `InferenceProvider`, in place of
  `EngineProvider`.
- A held job says what it reached as the types Protocol states:
  `checkpoint(JobCheckpoint)`, in place of `checkpoint(completedUnits,
  unitCursors = null)`; `fail(error, JobFailure? = null)`, in place of
  `fail(error, failureClass = null, completedUnits = null, unitCursors =
  null)`; and `cancel(JobReached? = null)`, in place of
  `cancel(completedUnits = null, unitCursors = null)`. Java's
  `checkpointFuture(JobCheckpoint)`, `failFuture(error, JobFailure)` and
  `cancelFuture(JobReached)` take them the same way, made with each type's
  `builder`.
- `JOB_CLAIM_CHANNELS` and `JOB_COMMIT_CHANNELS` are generated, in
  `xynolog/jobs/WorkerChannels.kt`. Java reads them from `WorkerChannelsKt`,
  in place of `ClaimsKt`: `WorkerChannelsKt.getJOB_CLAIM_CHANNELS()`.
- A default the service decides is no longer sent for it (protocol#109).
  `browse.resources` and `match.resources` send no `limit` of 100 and no
  `offset` of 0, `gather.annotation` no `contextWindow` of 2000, and
  `match.search` no `useSemanticScoring` of true, when the caller leaves them
  out: the service's own default applies. Options to `gather.annotation` that
  state nothing are not sent.
- `stateDir` takes Protocol's `xynolog.types.System`, and `thisPlatform()` is
  `thisSystem()`, where `Platform` was the SDK's own.
- `CacheState.status` is Protocol's `xynolog.types.CacheStatus`, where it was
  a `String`.
- The discovery types are Protocol's (protocol#126), in `xynolog.types`,
  where they were hand-written in `xynolog.discovery`: `DiscoveryState` is a
  `DiscoveryAbsent` or a `DiscoveryManaged`, `DiscoveryRead` is either or a
  `DiscoveryUnchanged`, and `DiscoveryDiff` is the type of
  `client/types/DiscoveryDiff.json`. `Absent`, `Managed` and `Unchanged` are
  removed. A `DiscoveryState` is no longer a `DiscoveryRead`, though
  `DiscoveryAbsent` and `DiscoveryManaged` are both. Java makes each with its
  `builder`.
- `DiscoveryAbsentReason` is the generated client type (protocol#124), and is
  `@Serializable` as its wire spelling.
- An upload's `UploadProgressStarted` and `UploadProgressProgress`, and the
  conformance driver's `ConformanceDriverLineProgressProgress`, state
  `totalBytes` as a `Long?` (protocol#121): a source of unstated length states
  none. Their builders no longer take it; `totalBytes(...)` sets it. Every
  upload today holds its bytes whole, and states its total.
- The timing a caller may set is two records generated from Protocol's
  `client/timing.json`, each member the entry its name says: `ClientTiming`,
  which `XynologClient` takes, and `xynolog.TransportTiming`, which
  `HttpTransport` takes, in place of `xynolog.http.Timing`.
  `ClientTiming.busRequestMs` is `busRequestTimeoutMs`, and the transport's
  `httpRequestMs` and `streamOpenMs` are `httpRequestTimeoutMs` and
  `streamOpenTimeoutMs`. The constructor, `copy` and `componentN` of each take
  its members in the table's order.
- `sessionFromKept`, `sessionFromKeptFuture` and `HttpSessionFactory` take
  `clientTiming` and `transportTiming`, after their other parameters: what the
  client and the transport of each session they build keep.
- `subscribeDiscovery`'s `intervalMs` and `HoverDwell`'s `delayMs` may be left
  out, and are then the table's `discoveryIntervalMs` and `hoverDelayMs`.
- `BOOT`, `TRANSPORT` and `REFRESH` read Protocol's `retry/rules.json`,
  which `xynolog.Tables.RETRY_RULES` carries as the generated
  `xynolog.types.RetryRules`, where each restated the table's statuses and
  methods.
- Protocol is pinned at protocol#134:
  - `xynolog.errors.RequestFailureCode` (a `busRequest` or `transport` code)
    and `DelegationFailureCode` (a `job`, `busRequest` or `transport` code)
    are generated from Protocol's client types. Each is a sealed interface
    that its vocabularies' enums implement, so a `BusRequestError`'s or a
    `TransportError`'s `reason` is a `RequestFailureCode`, and those and a
    `JobError`'s are a `DelegationFailureCode`. Each reads and writes as the
    code's text.
  - **Breaking:** a job's follower asks again for a status it could not get
    only when the new `FOLLOW` rule names the ask's code (`bus.timeout`,
    `bus.peer-unavailable`, `rate-limited`, `unavailable`). Any other failure
    of the ask ends the follower with that error, and the job is not
    cancelled. Before, it asked again after any failure. `RETRY_RULES` holds
    `FOLLOW`, `RetryFacts` gains `code`, and `RetryRules` requires `follow`.
  - **Breaking:** `XynologBrowser.setActiveKb` and `signIn` throw the new
    `xynolog.errors.UnknownKbError`, naming the id (`kbId`), for a knowledge
    base the registry holds no entry of, and change nothing it holds or keeps.
    Before, `setActiveKb` kept the id as the active one and built no session,
    and `signIn` kept the sign-in under it. It is a caller's mistake, and
    carries no code.
  - **Breaking:** `XynologError` no longer declares `code`. Each error of a
    vocabulary of `errors/codes.json` carries its own, as before, beside its
    `reason`; `UnknownKbError` carries none.
  - **Breaking:** an upload's bytes are a `ByteSource`, generated from
    Protocol's client type: an `open` function that gives the bytes afresh as
    an `InputStream`, and the `length` it states, or null. `PutBinaryRequest.file`
    is a `ByteSource`, and no upload takes a `ByteArray` any more;
    `xynolog.types.byteSourceOf(bytes)` (from Java,
    `ByteSources.byteSourceOf(bytes)`) makes one of bytes held whole. Each
    sending of an upload, a resend after no answer or a renewed credential
    too, opens the source afresh and closes what it opened, sent, refused
    or given up. A source that cannot be opened or read, whatever it
    throws, or that gives other than the length it states (the SDK checks
    it), ends the upload with a `TransportError` of code `error` whose cause
    is the source's own error, reported on the failure stream and never sent
    again. An opening that fails to close is reported there too, the same
    way, and changes nothing: the upload ends as its sending did. A source
    that states no length is sent chunked, with no `Content-Length`; its
    upload reports no `totalBytes`, and its span and bus log line state no
    size. Every upload's progress changes, a sized one's too: `totalBytes` is
    the source's length and `bytesUploaded` counts the source's bytes, where
    before both counted the whole multipart body. `PutBinaryRequest` is no longer
    `@Serializable`, and compares its `file` as the same source, not as the
    same bytes. The `InMemoryContent` double reads the source once. The
    conformance driver adds `upload-unsized`.
  - **Breaking:** `xynolog.types.BrowseFilesResponse` is gone, as Protocol
    removed it; `BrowseDirectoryResultResponse` refuses a member it does not
    name.
  - `BrowsePanelOpenEvent` carries an optional `anchorRect`.
- Protocol is pinned at protocol#136:
  - **Breaking:** a `ByteSource` is either of two kinds, a sealed interface.
    `ByteSource.Held(path)` is a file the host holds, a `java.nio.file.Path`.
    `ByteSource.Produced(open, length)` has the form every `ByteSource` had,
    and Java builds both with `new`. `byteSourceOf(bytes)` gives a
    `Produced`. The SDK opens a held file afresh for each sending, before
    the sending is made, and closes what it opened, sent, refused or given
    up. The file's stated length is the size of its opening as the upload
    begins, which the first sending reads, so a file that then reads more
    or fewer bytes fails as a length other than stated. A held file that
    cannot be found, opened or read ends the upload as a produced source
    that cannot does: a `TransportError` of code `error`, with its cause,
    reported and never sent again. One that opens and is not a regular
    file, a directory among them, cannot be opened as one, on every
    platform alike: its path's attributes say so once it is open, since the
    JDK reads no file's kind from a channel. One that cannot be opened reports
    `started` with no `totalBytes`, in a `content.put` span with no
    `content.size_bytes`, before it fails. Its progress counts its bytes, of
    its size. Every upload's `started` progress is reported once its upload
    has begun, not as `putBinary` returns, since a held file is opened
    there. The `InMemoryContent` double reads a held file too, as the
    transport does.
- Protocol is pinned at protocol#137:
  - The bytes constructor is the top-level
    `xynolog.types.byteSourceOf(bytes)`, Protocol's `byteSource` module's
    `byteSourceOf`; Java calls it as `ByteSources.byteSourceOf(bytes)`. No
    release had another name for it.
  - A held file states one length for the whole upload: the size it has
    when the upload begins, which `started` reports and every `progress`
    states as its total. A sending that finds the file another size, a
    resend after no answer too, sends nothing and ends the upload with a
    `TransportError` of code `error`, "the upload's source is N bytes, not
    the M it states", reported on the failure stream and never sent again.
    A source that failed is not sent again even in part: a resend throws
    its failure before any request is made. No release sent a held file
    otherwise.
  - **Breaking:** `XynologBrowser.signOut` and `removeKb` throw
    `UnknownKbError`, naming the id, for a knowledge base the registry holds
    no entry of and no sign-in is stored for, and change nothing it holds or
    keeps. A sign-in stored for an id it holds no entry of is forgotten, and
    a sign-out revokes it at its issuer. Before, either accepted any id.
  - The conformance driver adds `upload-held`, which uploads a file it
    writes as a held source, and `resize-held`, which rewrites that file.
- **Breaking:** `HeldJob.trace` is a `TraceCarrier`, never null (WORKER-CONTRACT
  T1). A job whose claim's reply arrived in no trace, as it does when no
  OpenTelemetry propagator is installed, states a fresh trace of its own.
  Before, it stated none. The reply's arrival is marked by its one
  `bus.recv:job:claimed` span, begun through the installed OpenTelemetry
  tracer with no parent, never under the span active as it is read, so the
  process's sampler decides the sampled flag, and the job takes that span's
  trace. Where the tracer records no span (none is installed, or its sampler
  drops it) the job's trace is fresh, its ids drawn from a cryptographic
  source, and written unsampled (`-00`). A frame's trace is read, and the
  trace its work continues written, as the wire carries one (W3C's),
  whatever propagator the process has installed.
- **Breaking:** every request is made with OkHttp, and the HTTP client every
  part that makes requests takes as `http` is an `okhttp3.OkHttpClient`, where
  it was a `java.net.http.HttpClient`: `HttpTransport`, `sessionFromKept` and
  `HttpSessionFactory`, `signInDevice`, `signOut` and `renewKept`,
  `beginAuthorization`, `completeAuthorization`, `beginSignIn`,
  `completeSignIn` and `describeConnection`, `ServiceToken` and `AgentToken`,
  and `httpDiscovery`. `com.squareup.okhttp3:okhttp` is an API dependency. A
  caller's client is used through `newBuilder()`, sharing its connections and
  threads, with its retries of a failed connection and its own timeouts
  turned off, whatever it says: the SDK owns every attempt and keeps every
  deadline. The SDK's own client speaks HTTP/1.1, follows no redirect but the
  discovery reader's, and keeps the JVM's default proxy selector and SSL
  context.
- The job-follow tests run on `runTest`'s scheduler, which the client they
  follow is given as its context and its clock: each wait ends at the
  instant it is due, and the times they hold are exact. They slept for set
  times on the wall clock and held each time to a margin, which a loaded
  host could outlast. The test of what is open in a knowledge base, written
  by another context while a session comes up, holds the session until the
  write is made. It waited 50 ms against a session that answered after
  300 ms. The test of an upload cancelled while its connection is stalled
  waits on the gateway's stall, not on its source going quiet, and holds no
  bound on what the source gave: how much the HTTP stack takes before it
  blocks is the host's, and on a starved host it can take the whole body.
- **Breaking:** a NaN or an infinity is refused wherever the SDK writes JSON,
  as RFC 8785 holds (protocol#153): JSON has no text for one. A `number`
  member and a double in an open payload were refused already, as a
  `SerializationException`, before an emit or a request is sent. The bus log
  wrote one as it is (`{"at":NaN}`) and now refuses it the same way, so an
  emit fails alike whether the log is on or not; a received frame whose
  payload holds one, which only a bare `NaN` or `Infinity` the reader admits
  can make, is still delivered, and the refusal goes to the transport's
  failures. A cache that keeps its values writes each one as its persister
  keeps it when it is put in, and keeps that text beside the value for the
  save: a value a caller puts in (`set`, `patch`) that the persister cannot
  write is refused in that call, with the writer's `SerializationException`,
  the cache left as it was, and a fetch's answer it cannot write fails the
  fetch. It was found only by the debounced save, in a task nobody awaited.
  `CachePersister` gains `written(key, value): String`, the value as it is
  kept, which every implementation of it must now have, and its `save` takes
  those texts (`Map<K, String>`) in place of the values. An event whose value
  a kept cache cannot write is taken as an unreadable one, which asks again
  for every key held.
- **Breaking:** the sign-in store's file is written in the one layout every
  SDK writes, the text Protocol states (protocol#160): two spaces to a
  level, each member and item on its own line, `"name": value`, every
  object's members in the order of their names by UTF-16 code unit at every
  depth, as RFC 8785 orders them (a member the SDK does not understand among
  them), `{}` and `[]` when empty, each number by the number writer (`1.0`
  is `1`), and one newline at the end. Members were written in the order
  they were read or made, and a number as the JVM prints a double
  (`1.0`, `1.0E21`). The store's tests run Protocol's `layout` table: the
  text written for each document, and each file the store never writes over.
- **Breaking:** a read of the sign-in store's file that holds, anywhere, a
  number no double holds (`1e400`) fails, with a `SerializationException`,
  as a read of a file that holds no JSON object does (protocol#168): a
  stack's sign-in, the whole document, and the read a forget, keep or
  renewal makes. Such a file was read, the number kept as its text.

### Removed

- A `Cache`'s `saveDebounceMs`: it saves after Protocol's `saveDebounceMs`.
  Java makes one with `Cache(fetch, persister, context)`.
- `StoragePersister`'s `maxBytes`: a document larger than Protocol's
  `maxStoredBytesCount` loses the entries received longest ago, until it fits.
- `xynolog.types.Stated` is removed. No member of Protocol is both optional
  and nullable, so a model's optional property is a nullable type, absent when
  null.

### Fixed

- A typed read of an `integer` member holding a number whose exponent no
  32-bit integer holds (`1e-9223372036854775809`, `1e-2147483649`,
  `0e9223372036854775808`) reads it as the double nearest it, 0, and refuses
  it for its least (an `attempt` below 1 is `malformed`). The Required table
  threw `NumberFormatException` out of the read to its collector.
- `HttpTransport`'s stream goes on past a line holding a bare word with the
  bus log on. The bus log threw `NumberFormatException` for it, which closed
  the transport; such a line is now no frame, and never reaches the log.
- `xynolog.testing.FaultyTransport` marks each frame's arrival as the HTTP
  transport does (`bus.recv:{channel}`, a span in the trace the frame was sent
  under), and delivers it in the trace that returns. A reply, sent under none,
  is in the trace its arrival began when the installed tracer records it, so
  a job held over the double is in that trace, and a parent-based sampler
  records what is done for it. It was delivered in no trace, and the job held
  in an unsampled one of its own.
- `Frame.trace`'s documentation states the trace a frame is delivered with
  as Protocol does (protocol#149): its `bus.recv:{channel}` span's when the
  installed OpenTelemetry tracer records that span, and otherwise the trace
  the frame was sent under, so a frame sent under none has none when no
  tracer is installed or the sampler drops the span. It said only that a
  frame sent under a trace has one. Tests carry the frames
  `bus/frame-cases.json` delivers sent under no trace on a transport's
  stream, and hold the trace each is delivered with under each of the three,
  as its channel's readers, the client's bus and a typed read are given it.
- `InMemoryContent`'s `putBinary` fails a source as `HttpContentTransport`
  does, by the same reading: a source that cannot be opened or read, or that
  gives other than the length it states, ends the upload as a `TransportError`
  of code `error`, the source's own error as its cause, and nothing is stored
  or recorded. What it opened is closed however the upload ends. It threw the
  source's error from `putBinary` itself, and kept a source that gave other
  than the length it states.
- `MarkStateUnit` and `YieldStateUnit` end a delegated job however its
  follower ends. A follower that threw an error that is no
  `DelegationFailure` left the job looking under way: still delegating or
  generating, its id and its progress held. It now ends as a failed job does,
  its progress cleared, with no `failure`, and the error is thrown on to the
  client's scope.
- `XynologBrowser.removeKb` revokes the sign-in it forgets at its issuer
  (RFC 7009, at the stored sign-in's `revocationEndpoint`, where it states
  one), as `signOut` does: in the background, so the removal waits on no
  issuer, and an issuer that refuses or does not answer changes nothing the
  registry holds or keeps. It revoked none, and the refresh token stayed good
  at the issuer until it expired.
- An event that carries an annotation a resource's annotation list lacks
  adds one to the `total` the client holds with the list, and the client
  keeps that total for the person; one that replaces an annotation keeps it.
  The appended list kept the total the gateway first answered.
- A worker's `job:fail` for a job it holds when its claims stop is sent in
  the job's trace, as every other message of the job is (WORKER-CONTRACT
  T1). It was sent in the trace of whoever called `stop`.
- A session's ask of who its token is that the gateway answers with a
  status, a 503 included, is not sent again: any status is its answer. Only
  an ask that got no answer (its connection failed or closed before any
  response) is sent once more. It was sent again on every status the
  `transport` retry rule retries.
- A read that got no answer reaches the gateway twice, the SDK's send and
  its one resend (TRANSPORT-CONTRACT.md, Failures), not four times: the JDK's
  client sent a GET whose connection closed before any response again
  beneath the SDK. A who-am-I ask that got no answer is sent twice, where the
  gateway received four. No client beneath the SDK follows a 503 that says to
  come back at once (`Retry-After: 0`) either.

## 0.8.1

### Added

- The publication carries the POM Maven Central takes (name, description,
  URL, license, developer, SCM, issue tracker), a sources jar and a javadoc
  jar.

### Changed

- The README is the artifact's front page: it says what the SDK is, how to
  depend on it with Gradle or Maven and take releases up to the next minor,
  and then shows a first program, connecting to a knowledge base and saying
  its name, before connecting, signing in and the eight verbs. How the SDK
  itself is built moves to CONTRIBUTING.md, which the README's last line
  links to.

### Fixed

- kotlinx-serialization-json and kotlinx-coroutines-core are `api`
  dependencies, in the POM's compile scope: the public API takes and
  returns their types (`JsonObject`, `KSerializer`, `StateFlow`), so a
  consumer compiles against them without declaring them itself.
