# Changelog

The changes to the Xynolog SDK for TypeScript, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Representation`, `checksum` is required of the type, where it was
  optional.
- **Breaking:** `ARCHIVIST_LAYOUT` states every kind of file there is in a
  knowledge base's folder, as `files`: where it is, how it is written, the
  schema it keeps to, and who writes it (protocol#343). Its project file and
  the files that had a table of their own, `chosenFiles`, are among them. A
  log's place is its `directory`, where it was its `path`, and `stackDirectory`
  is where the stack's documents are. What the Archivist makes again from the
  record is a table of its own, `ARCHIVIST_DERIVED`.
- **Breaking:** of the functions that fill a text,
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
  rules (protocol#351). `STEWARD_RULES` has `definitions`: each word that is
  defined, and each way for it to be so. `STEWARD_WORDS` has `facts`, the words
  that need code of their own, where it had `predicates`. A part of a rule is a
  `StewardRulePart`, whose word is any there is.
- The comments of `GENERATABLE_MEDIA_TYPES` and of `ResourceViewer`'s toolbar
  props no longer name the Browser, which is gone.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `mayStillRun` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun.

## 0.8.5

### Added

- `ResourceOrigin` and `OriginLearned` (Protocol c307272, protocol#267): the
  address a resource came from, an absolute URI, and how that address was
  learned: `given`, `read` or `stated`. An upload states one as
  `PutBinaryRequest`'s `originatedFrom`, and its form carries it as JSON text,
  in one field. An upload that states none sends no such field.
  `YieldCreateCommand` and `ResourceCreatedPayload` have the member too.
- The sdk conformance driver's `put` takes `originatedFrom`, a
  `ResourceOrigin`, for Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `job.create(job, askedOf)` asks for a job, a `JobDescription`, and answers
  with the job, which its caller need not follow. `job.take(job, instrument)`
  takes one that waits, and `job.complete(job, result, instrument)` and
  `job.release(job, reached, instrument)` end the attempt of whoever holds it.
  Each is answered with whether it was `accepted` and the `job` as it stands,
  so somebody who comes too late is told who has it, and nothing rejects.
- `job.workers()`: the accounts whose programs take jobs, and what each of their
  workers accepts. `browse.profiles(dids)`: everybody a knowledge base knows by
  name, or those of some DIDs, for whoever is to ask somebody by name.
- `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText` take
  `askedOf`, whom the job is asked of, and left out, anybody.
- `Worker`: one of the things a program runs that take jobs, with the `id` it
  was made with, what it `accepts`, and its `engine` and `limits` where it has
  them. A program makes each once, when it starts, and gives it to `job.claim`
  of whatever client it has. So the job in hand, and an end that was not
  answered, outlive a client that is replaced. A client tells the queue which
  workers it runs before any of them claims, and again when that changes, and
  ends what a killed run of the program left.
- A held job is given back with `release`, with the units it reached: it waits
  for somebody again, and no try is spent.
- What was made for a job, by the record and by nobody's word: the `made` of a
  `Job` that ended, a `JobMade`, which counts the annotations or names the
  resource or the text.
- `jobDescription`: what a job asks for, read from the job, as a `JobRequest`.
- A resource's scope carries the recorded cancellation of a job,
  `job:cancelled`, a `JobCancelledPayload` (protocol#273), and that a job was
  given back, `job:released`, a `JobReleasedPayload` (protocol#328).
- `longestOf`, how many characters a schema lets a text have, where it says.
- `createJobsStateUnit`: every job of a knowledge base, or of one of its
  resources, as one `JobsState` an app observes: this client's own and everyone
  else's, the open ones and each that ended in the last day (protocol#290). It
  lists them each time the stream opens and takes each change as the dispatcher
  announces it.
- `job.list`: one page of the jobs a knowledge base's queue has, or of one
  resource's, oldest first, the ended among them (protocol#274 and
  protocol#290). Its `JobListRequest` states a `limit`, 1 to 200, and the place
  the page begins `after`: the `next` of the page before. A page with no `next`
  is the last.
- `job.announce$`: every `job:announce`, a job as the queue has it after a
  change, or the id of one the queue has let go of (protocol#290).
- A job's `metadata` has a `revision`, which each change of the job raises, and
  the `params` of a job of one annotation name it, as `annotationId`
  (protocol#290).
- Who asked for a stop, and when: `cancelRequested` of a `JobRunning` and of a
  job that ended after it was asked for, a `JobStopRequested` (protocol#273,
  protocol#276 and protocol#328).
- `SpecificResource` has a `selector`: the passage of its source it names, as
  a generation's citation states it (protocol#271).
- `WORKER_GENERATION_CHOICES`: the tasks and the structures a generation can
  be asked for, each with the label a client offers it by (protocol#272).
- `busRequestCodeByWireCode` and `unrecognizedFailureCode` (`@xynolog/core`):
  the code a request fails with for each code its failure reply can state, and
  for a failure that states none the SDK knows.
- A resource can hold several files (protocol#277). `yield.representation` adds
  one to a resource, over the content transport's `putRepresentation`: its
  progress is an upload's, and awaited it gives the `AddRepresentationResponse`,
  the representation as the resource holds it.
- `PutBinaryRequest` has `representations`: a new resource's further files,
  each a `PutRepresentationRequest`, sent with it in one upload. The upload's
  progress is one count of all its files' bytes, and its total the sum of
  their lengths, absent where one states none.
- `browse.resourceRepresentation` and `browse.resourceRepresentationStream`
  take a `checksum`, and so do `getBinary` and `getBinaryStream`, as
  `GetBinaryOptions`: they read the representation of the resource that has
  it. Without one they read the display, as before.
- `application/vnd.apple.drawing` is a media type of the registry.
- `sourcesOf`: the source of each file an upload brings. `lengthOf` takes
  several sources, and gives the sum of their lengths.
- The sdk conformance driver's `put` and `upload` take `representations`, for
  Protocol's `sdk/wire`.
- `ServiceStatus` has a `container`, a `ServiceContainer`: the container a
  service runs in, by its name, the image it was started from, the most memory
  it may use and when it was started (protocol#281).
- `service-texts` gains a function for each answer the Archivist gives a file
  added to a resource, such as `archivistMessagesHttpRepresentationPlaceTaken`,
  and for its refusal of new content sent to another place than the display's
  (protocol#277).
- `Instrument` (protocol#279): one thing an act was done with, such as a model,
  a text extractor, an application or a pen. It has a `name`, and may have a
  `provider`, a `version` and `settings`: numbers, texts, and true or false,
  under names of the writer's choosing. It is the caller's own word, which the
  knowledge base records beside who acted, and never checks. An `Annotation`, a
  `ResourceDescriptor` and a `Representation` have the `instrument` of the act
  that made them, and a `StoredEventResponse` its own.
- The calls that record something take an `instrument`, optional, and last but
  in `commit`: `frame.addEntityType`, `frame.addEntityTypes`,
  `frame.addTagSchema`, `mark.annotation`, `mark.delete`, `mark.archive`,
  `mark.unarchive`, `mark.updateEntityTypes` and `bind.body`, and a held job's
  `commit`, `complete`, `fail` and `release`. An upload states one as
  `PutBinaryRequest`'s `instrument`, each further file its own as
  `PutRepresentationRequest`'s, and a clone as `CreateFromTokenOptions`'. Each
  call says its own, and none is kept for the next. An end the SDK says of
  itself carries none.
- The sdk conformance driver's `put` and `upload` take an `instrument`, and so
  does each of their `representations`. The worker conformance driver's
  `commit`, `complete`, `fail` and `release` take one.
- `@xynolog/react-ui` shows what an act was done with, each thing by its name:
  `HighlightEntry`, `CommentEntry`, `AssessmentEntry`, `TagEntry` and
  `ReferenceEntry` in the line that names the maker, `HistoryEvent` beside the
  one who acted, as `Ann, with gemma3:27b`, and `ResourceInfoPanel`, which takes
  the resource's `instrument`, in a row of its own.
- `PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind of
  id of its own, with `principalDid` to make one and `isPrincipalDid` to ask.
- `ArchivistStreamName` (protocol#296): what a log of a knowledge base's record
  is called: `resources/` and a resource's id, `vocabulary`, or `principals/`
  and the DID of a person or an agent. The Archivist's routes gain those that
  read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `service-texts` gains a function for the Archivist's refusal to start over an
  event file that is in no log, `archivistMessagesBootMisplacedEvents`, and
  those for what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `ConformanceStepBackendBackend` gains `'added'`.
- `service-texts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory` (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `yield.message` uploads one as a turn, `yield.turn` makes a
  resource the knowledge base has a turn, and `mark.nameConversation` names
  the conversation. Their ids are kinds of their own, `ConversationId`,
  `TurnId`, `RunId` and `CallId`, and the caller makes them.
- `client.conversation`, a `ConversationNamespace`: what is recorded of a model
  run over a conversation (protocol#303). `startRun` says what the model is
  given and shown, `callTools` each tool it calls, with its arguments, a
  `ToolArguments` of any JSON, `returnTool` what came of one, and `endRun` that
  the run ended with no answer. `yield.givenText` keeps a text a model is
  given, its instructions or the definitions of its tools: the same text is one
  resource.
- `browse.conversations`, `browse.conversation` and `browse.conversationRun`:
  live queries of the conversations a knowledge base has, of one, as a
  `Conversation`, and of one run over it, as a `ConversationRunDetail`
  (protocol#303). They are asked again when a turn is added, a conversation is
  named, and a run starts or ends.
- A `ResourceDescriptor` and a `ResourceCreatedPayload` have `madeAs`, which
  says that a resource was made as a `message`, as `instructions` or as
  `tool-definitions`, and `browse.resources` takes `madeForConversation`, which
  admits those alone, or none of them (protocol#303).
- Each of `gatewayRoutes` says whether it takes an `Idempotency-Key`, as
  `keyed`, and `givenTextFormats` is the media type of each text a model is
  given. `repeatable` says whether a request can be sent again without a second
  effect.
- `inMemoryContent` keeps a message and a given text as resources, and gives a
  conversation and a run as its `seedConversation` and `seedConversationRun`
  stored them: it is an `InMemoryContent`.
- `@xynolog/react-ui`'s `ReferencesPanel` lists a conversation a resource is
  part of by its title, beside the annotations that refer to it, and links to no
  page for it. The history says of each event of a conversation that it is one.
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `CHANNEL_FACTS`: every channel's `ChannelFacts`, by its name. A channel's
  facts are what its payload is (`shape`, a `ChannelShape`), the schema a
  payload emitted on it is validated against (`validate`), its `kind`,
  `audience` and `effect`, whether it never crosses the wire (`inProcess`), who
  may emit it (`mayEmit`), whether its emitter may say what they did it with
  (`instrument`), how it is delivered (`delivery`), and the stamps its payload's
  schema declares (`stamps`). The `shape` of an event of the record gives its
  `RecordStream`: what the stream it is in is of (`kind`), and the member of the
  event that says which one (`namedBy`). What is absent is null.
- `yield.anchoredText(resourceId, data)`, and the content transport's
  `putAnchoredText`: the text of a file whose bytes are not its text, such as a
  PDF, with the place of each word, added as one of its resource's files
  (protocol#307). A `PutAnchoredTextRequest` says which bytes it was read from,
  as `contentChecksum`, and, where those have a text already, which one it
  `replaces`. A `Representation` has a `contentChecksum`, which says of an
  anchored text what it was read from.
- `yield.delegateAnchoredText(resourceId, params, askedOf)`: asks a worker to
  read a file for its text, and follows the job (protocol#308). Its result, an
  `AnchoredTextJobDone`, says what became of the text.
- `getAnchoredTextChecksum`: which of a resource's files is the text of what it
  now shows, or why there is none.
- `unpackAnchoredText`: the text and the place of each word that such a file
  holds, or the decline that says why there is none.
- `inMemoryContent`'s `seedAnchoredText(resourceId, answer)`: what a read of the
  resource's anchored text gives. With none seeded the read fails, as
  `not-found`.
- `inMemoryContent` takes an anchored text, and refuses one as a knowledge base
  does. Its `representations` gives what a resource holds, for a test to answer
  the resource's description with.
- `job:ask`, by which a service has the queue hold a job that a rule asks for,
  and `JobRule`, the rule: a job's `metadata` and the events of its attempts name
  it where nobody asked for the job (protocol#311). `service-tables` gains what the
  service that asks goes by: `STEWARD_FOLLOWED`, `STEWARD_RULES` and
  `STEWARD_WORDS`.
- `service-texts` gains a function for each refusal of an anchored text, such as
  `archivistMessagesHttpRepresentationTextReplaced`, and for what a worker says
  of a file it reads.
- `READER_TIMEOUT_MS`, how long what reads a file for a worker may take over one
  page, and `MAX_GENERATED_BYTES_COUNT`, how large a file a worker makes may be
  (protocol#308).
- `@xynolog/react-ui`'s `ResourceInfoPanel` says of a resource's anchored text
  who added it, what it was made with, and when.
- `@xynolog/react-ui` says whose a job is, wherever it shows one (protocol#328):
  of one that waits, since when, whom it was asked of, and how the attempt
  before ended, where there was one; of one that somebody has, who, and when
  they last said something of it. It says who asked for a job to be stopped, and
  that the job goes on until it stops. A job that failed is shown as that, with
  why, until it is dismissed.
- `@xynolog/react-ui`'s `AnnotationHistory` gives each event of a job its own
  words, that it was given back and that a stop was asked for among them, and
  names whom the event is about. It named the queue, which records it
  (protocol#328).
- `useJobWorkers(client)`, of `@xynolog/react-ui`: who takes jobs at a knowledge
  base, and what each of their workers accepts. `CollaborationPanel` takes it as
  `workers`, and says of each engine which jobs are done with it (protocol#328).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods in `CONTROL_METHODS`, for
  the workers of a machine (protocol#295). `workers.list`, `workers.add`,
  `workers.remove`, `workers.give` and `workers.withdraw` are for the workers
  this machine runs: each is a `MachineWorker`, which can be added, removed,
  and switched on or off for one knowledge base. `identity.workers.list`,
  `identity.workers.grant` and `identity.workers.revoke` are for the workers
  that other people run and one knowledge base lets in, each an
  `IdentityWorker`.
- `StackStartParams`, `StackStopParams` and `LogsFollowParams` take a `worker`,
  the name of the one worker that is meant. `ServiceStatus` and `LogRecord`
  have it too, for a worker's row and a worker's line (protocol#295).
- `WorkerPool` states the `workers` a machine provides beside those of its
  knowledge bases, each with the engine of each kind of job, as `JobEngines`
  has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `RepresentationNotAcceptable`: a 406's body, which says why a resource has
  nothing of the media type asked for (protocol#339), with the words of its two
  reasons in `service-texts`, `archivistMessagesHttpContentTextNotYet` and
  `archivistMessagesHttpContentNoSuchType`. `gatewayResponseHeaders` names
  `contentLocation` and `vary`, and `gatewayRoutes` a description read with a
  media token, `getResourceRepresentationWithMediaTokenAsLdJson`.

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`. `ARCHIVIST_LAYOUT`
  names it, as `folder`, and says where its project file and its stack's
  documents are, as `projectFile` and `stack`. `archivistLayoutStackInference`
  gives the place of an Inference document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `archivistLayoutStreamsResourcePath` and
  `archivistLayoutChosenFilesAnchoredTextPath` give the paths.
- **Breaking:** `@xynolog/core/testing/axioms` needs `fast-check` 5.0.1 or
  later in 5, where it needed 4.8. It is an optional peer of `@xynolog/core`:
  a program that does not import the axioms needs none.
- **Breaking:** `assertStateUnitAxioms` (`@xynolog/core/testing/axioms`) gives a
  promise, which rejects on a violation where the call threw: `await` it. In 5,
  `fast-check` reports every property's failure that way.
- **Breaking:** `@xynolog/core/protocol-data` is gone from `@xynolog/core`: only
  tests read Protocol's printed tree. The tests of Xynolog's own repositories
  read it through `@xynolog/protocol-data`, a package that is only in the
  SDK's artifact bundle and that no registry holds. The types of the tables the
  SDK carries stay, and `Shape`, what `readOfShape` reads a value as, is now
  exported.
- **Breaking:** Protocol c307272 (protocol#267): the `originatedFrom` of a
  `ResourceDescriptor` and of a `ScoredResource` is a `ResourceOrigin`, where
  it was a `string` that no released service wrote. A reader built on an SDK
  of 0.8.4 or earlier refuses a reply that holds one.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `job.status` gives a `Job`, where it gave a `JobStatusResponse`, which is
  gone. Its `status` tells which
  state it is in, such as a `JobComplete`. Its id, type, requester and
  creation time are in its `metadata`, and its `params` are there too. A
  dispatcher that answers the old shape is refused: a follower that asks one
  for a job's status ends with an error.
- **Breaking:** a `YieldJobDone` states its `citations`, those made, and its
  `citationsDropped`, those the model wrote that were not (protocol#271). A
  worker that completes a `yield` job states both, and a completion without
  them is refused.
- **Breaking:** a `DelegationObservable` gives the job itself (protocol#328): a
  `Job` each time the queue has changed it, as it was asked for first, and
  awaited, the `JobComplete`. It gave a `JobEvent` for each frame a worker sent.
  A job that waits again after a failure is given as that, with its
  `lastAttempt`, and a job that failed or was cancelled is given before the
  follower fails with it. A follower gives up on no job by itself: whoever has
  it may be a person. So `yield.delegate` takes no stall deadline.
- **Breaking:** `job.claim(worker, options)` takes a `Worker`, and
  `ClaimOptions` holds waits alone. It took what the worker accepts
  (protocol#328).
- **Breaking:** a held job has no `start`: claiming it is what starts it. Its
  `complete` and `fail` resolve with a `JobReply` once the queue has answered,
  and say the end again until it does, where they resolved once it was sent. A
  held job has no `cancel`: asked to stop, it says `release`. Its `annotationId`
  is gone, and `cancelled` is aborted as well when the queue no longer has the
  job held in this attempt (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** `job.cancel` resolves with a `JobReply`, where it resolved with
  whether the job was cancelled, and takes an `instrument` (protocol#328).
- **Breaking:** a `MarkJobDone` states what was `found` and not what was
  `persisted`, and a `YieldJobDone` names no resource: the job's `made` says
  what the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and `instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `attempt` beside the `jobId` (protocol#328).
- `mark.annotation` takes a `MarkAnnotationRequest`, which has what a
  `CreateAnnotationRequest` has, and the `jobId` and the `attempt` of the job the
  annotation is for, where it is for one (protocol#332).
- **Breaking:** a `MarkStateUnit` and a `YieldStateUnit` hold the job as it
  stands, as `job$`, which `dismissJob` lets go of, in place of its `jobId$`,
  its `progress$` and its `outcome$` or `progressMotivation$`, and
  `requestDelegate` and `generate` take `askedOf` (protocol#328).
- **Breaking:** `BusRequestErrorCode` has `bus.not-registered`, of a claim by a
  worker the queue was not told of, and no `bus.unauthorized`: no account is
  refused a claim for what it is (protocol#328).
- **Breaking:** an `EngineEntry` and an `EngineWithLimits` have no `jobs`:
  `job.workers()` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** the interface `JobNamespace` has `announce$`, `list`, `create`,
  `take`, `complete`, `release` and `workers`, and `BrowseNamespace` has
  `profiles`, which a class of a caller's own that implements it must have too.
  `job:cancelled`, `job:cancel-accepted` and `job:released` are each a
  `PersistedEventType`, so a `switch` that must name each needs a case for them,
  and none for `job:started`: a `job:assigned` is what starts an attempt.
- **Breaking:** the `rel` of a `Representation` says only what the file is for:
  `display`, `source`, `thumbnail`, `preview`, `optimized`, `anchored-text` or
  `other` (protocol#277). `original` and `derived` are gone.
  `getPrimaryRepresentation` returns the display, wherever in the list it is,
  and `undefined` where there is none, where it returned the first of the list;
  `getPrimaryMediaType`, `getLanguage` and `getStorageUri` read the same one.
  This SDK refuses a resource whose representation a service still says is
  `original` or `derived`, and an SDK of 0.8.4 or earlier refuses every resource
  whose display says `display`.
- **Breaking:** the `limits.memory` of a stack document's `Resources` is a
  `MemoryLimit`, a type of its own over `string`, where it was a `string`
  (protocol#281).
- **Breaking:** the interface `IContentTransport` has `putRepresentation`, and
  its `getBinary` and `getBinaryStream` take a `checksum` among their options.
  A class of a caller's own that implements it must have the first and read by
  the second.
- **Breaking:** the interface `YieldNamespace` has `representation`, which a
  class of a caller's own that implements it must have too.
- **Breaking:** `UploadObservable` is generic, `UploadObservable<T>`: awaited, or
  run, it gives `T`, what its upload was answered with. What its constructor
  is given takes a second argument, `answered`, which it calls with that
  answer; an upload that completes without calling it is rejected.
- **Breaking:** the `mimeType` of `@xynolog/react-ui`'s `AnnotateView` has no
  default, where it was `text/plain`, and that of `BrowseView` takes
  `undefined` too: a resource with no display. Of such a resource either view
  says that there is no display, and offers no download, `ResourceViewer` and
  the viewer page show the same, and `useResourceContent` reads nothing. Each
  took it for plain text.
- The live queries that show resources, `browse.resource`, `browse.resources`
  and `match.resources`, ask again when a representation is added to one or
  removed from it (`yield:representation-added` and
  `yield:representation-removed`).
- An upload of a file whose `format` holds a line break is refused with a
  `TransportError` coded `error`, and nothing is sent. What followed the line
  break was sent as a header of the file's part, unless the file was a `File`,
  whose part states its own type.
- `inMemoryContent`, asked of what it does not hold, fails with a
  `TransportError` coded `not-found`, its `details` a `status` of 404, as a
  real transport fails it. It was a plain `Error`.
- **Breaking:** a held job sends a batch again when nobody answers its commit
  (protocol#302), where it asked the record whether the batch's last annotation
  was there. `commit` does so for up to twice `markCommitTimeoutMs`, two minutes
  unless a worker states another, and then rejects with the failure of its last
  sending. The record's refusal rejects at once. After an answer that cannot be
  read, which rejected at once too, the batch is sent again, once. `complete`,
  `fail`, `release` and the claims' `stop` end a commit that waits for the
  record, which rejects as `bus.closed`, where it went on waiting. `commit`
  takes a `signal` after its `instrument`, by which its caller abandons it, and
  copies the batch whole at the call. `ClaimOptions` has a new
  `markCommitAgainMs`, how long a commit waits to send its batch again after any
  failure but a timeout, which is followed at once.
  `DurabilityEvidence` is gone, and the `durability` of `JobFailedPayload` and
  `JobCompletedPayload` with it. `JOB_COMMIT_CHANNELS` names the replies of
  `mark:commit` alone: a worker that asks for an annotation names the replies of
  `browse:annotation-requested` itself.
- **Breaking:** `extensionForMediaType` answers `undefined` for a media type
  the registry has no row for, where it answered `.dat`, which no row states. A
  caller that must name content of any type gives the extension itself.
- GIF, WebP, SVG, BMP, TIFF and ICO are viewed and annotated as PNG and JPEG are
  (Protocol 9068158, protocol#282): in `MEDIA_TYPES` the `render` of each is
  `image` and its `anchoring` `spatial`, where both were `none`.
  `@xynolog/react-ui` shows them, offers the shapes to draw on them, and
  previews one chosen for upload. A shape is counted in the size the browser
  gives the picture. Firefox gives some SVGs with a `viewBox` and no size
  another than Protocol does, so a shape drawn there on one lies elsewhere in
  other browsers.
- A picture that does not load gets from `BrowseView` and `AnnotateView` what a
  type with no viewer gets: its type and its download, and no toolbar. It was
  shown as the browser's broken image, with no way to the file. Chrome shows no
  TIFF, so that is what a TIFF gets there. The compose page takes away the
  preview of a picture the browser cannot show.
- **Breaking:** `SvgDrawingCanvas`, `MediaRendererProps` and
  `AnnotateMediaRendererProps` have an `onLoadError`, which is called when the
  content does not load. `BrowseView` and `AnnotateView` give it to every
  renderer, a host's own among them. A program that mounts the canvas or a
  renderer itself must give one.
- **Breaking:** Protocol 869db68 (protocol#284): audio and video can be
  annotated, at a span of their time. In `MEDIA_TYPES` the `render` of each of
  their types is `audio` or `video` and its `anchoring` `media-fragment`, where
  both were `none`. A `RenderMode` and an `AnchoringModel` have the three values
  more, so a `switch` that must name each needs a case for them.
- `@xynolog/react-ui` plays audio and video in the browser's own player, by its
  new `AudioBrowseRenderer` and `VideoBrowseRenderer`. One the browser does not
  play still gets its type and its download. The player goes on from its place,
  at its speed, when its address is renewed. Nothing there marks a span yet:
  `defaultAnnotateRenderers` has no entry for either, and a host's
  `annotateRenderers` may give one.
- `ResourceViewer` opens for reading what it has nothing to annotate with,
  though `annotateMode` is on: audio, video, a type with no viewer and a
  resource with no display. The last two then say that there is no preview,
  where they said that annotating is not supported. The new `annotateRendererOf`
  says what a render mode is annotated with, if anything.
- `BrowseView` has a Mode control only where it is given an `onModeChange`.
  Without one, the control did nothing.
- **Breaking:** Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`,
  which `SupportedMediaType` gains. A `switch` or a `Record` that must name each
  names it too.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `MarkArchiveCommand` has no `storageUri` and no `keepFile`, and
  `MarkUnarchiveCommand` has no `storageUri`. `mark.archive` and
  `mark.unarchive` never sent one. The service text
  `archivistMessagesRefusalsUnarchiveWithoutFile` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `yield.resource` and `yield.createFromToken` fail for such a place, and a
  generation that names one fails once its content is made. `service-texts`
  gains the words of the refusal, `archivistMessagesRefusalsStorageUriHidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `gatewayRequestHeaders` names its headers `range` and `ifRange`,
  `gatewayResponseHeaders` `acceptRanges`, `contentLength` and `contentRange`,
  and `service-texts` gains the words of the refusal,
  `archivistMessagesHttpContentRangeNotSatisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `annotationOfSpan` and `annotationOfResource` take no `generator`,
  and `PutBinaryRequest` and `YieldCreateCommand` have none. An annotation that
  states a `creator`, a `generator`, a `wasAttributedTo` or an `instrument` of
  its own is refused. What a generator's `provider`, `model` and `parameters`
  said, an `Instrument` says in its `provider`, `name` and `settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `AgentSoftware` has no `provider`, `model` or `parameters`, and `AgentPerson`
  no `nickname`, `email`, `email_sha1` or `homepage`. `AgentOrganization` is
  gone. An agent's `@id` is required. The `generator` of an `Annotation`, a
  `ResourceDescriptor` and a `ResourceCreatedPayload` is one agent, never a
  list, and a `ResourceClonedPayload` has one; both payloads always state
  `generator`, `creator` and `wasAttributedTo`. This SDK refuses an agent that
  has any other member, as a log written by an earlier release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: the gateway refuses an emit of one. A worker's account needs
  no role.
- Of the refusals in `service-texts`,
  `archivistMessagesRefusalsAnnotationWithProvenance` takes the place of
  `archivistMessagesRefusalsAnnotationWithCreator`,
  `archivistMessagesRefusalsExecutorNotSoftware`,
  `archivistMessagesRefusalsGeneratorNotExecutor`,
  `archivistMessagesRefusalsMultiAgentAnnotation` and
  `archivistMessagesRefusalsMultiAgentCreate`.
- **Breaking:** `@xynolog/react-ui`'s `renderAgentLabels` and `creatorName` are
  gone, and `renderAgentLabel` gives an agent's `name`, or its `@id` where no
  name is known (protocol#279). `ResourceInfoPanel` has no `generator`: it
  attributes a resource to those its `wasAttributedTo` names alone. The entry of
  an annotation, a tag's and a reference's too, names its author, and its maker
  only where that is another.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` requires a `storageUri`, and
  `yield.createFromToken` sends it as it is given. The SDK made the place from
  the clone's title, at the root of the working tree, so two clones with one
  title shared a file, and a title with no letter a to z and no digit failed.
  `deriveStorageUri`, which made it, is gone. `storageFileName` still makes a
  file name from a title, for a program that proposes a place.
- **Breaking:** the compose page saves a clone at its save location, which it
  dropped. It proposes a free name beside the source, such as
  `my-document-2.md`, with the extension of the format the clone is stored in,
  and `ComposePageStateUnit`'s `save` fails for a place where there is a file or
  a folder already. `CloneData` has `sourceFolderNames`, the names in the
  source's folder, which a program that makes a `CloneData` gives.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave nothing. `frame.addEntityType` gives `true` for a
  type the knowledge base did not have, and `frame.addTagSchema` for a schema
  that is new or differs from the one under its id; each gives `false` where
  there was nothing to change. `frame.addEntityTypes` gives the types that were
  new, in the order they were given. The interface `FrameNamespace` says so
  too, for a class of a caller's own that implements it. An Archivist that does
  not say is refused.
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
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `referencedBy` of a `GetReferencedByResponse` is of
  `IncomingReference`s, each an `AnnotationReference`, which takes the place of
  `GetReferencedByResponseReferencedByItem`, or a `ConversationReference`. Each says
  which it is by its `kind`, and a reply whose references have none is refused.
- **Breaking:** the interface `IContentTransport` has `putMessage`,
  `putGivenText`, `getConversation` and `getConversationRun`, and
  `BrowseNamespace`, `MarkNamespace` and `YieldNamespace` have the methods
  above, which a class of a caller's own that implements one must have too. A
  `switch` that must name each `CacheQuery` or `PersistedEventType` needs a case
  for the new ones.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential.
- Of the functions of `service-texts`, `archivistLayoutStreamsResourcePath`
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
  `service-texts` gains the words of the refusals,
  `archivistMessagesRefusalsStorageUriTaken`,
  `archivistMessagesHttpUploadPlaceEmpty` and
  `archivistMessagesHttpRepresentationPlaceEmpty`.
- `inMemoryContent` replaces no file either: bytes a resource does not hold
  yet, sent to a `storageUri` where a file is already, fail with a
  `TransportError` coded `conflict`, its `details` a `status` of 409, as they
  do at a gateway, and nothing of that upload is stored. A test that uploads
  twice gives each upload a `storageUri` of its own.
- **Breaking:** what is given an address and nothing else, such as an image, a
  player or a download link, is given one that opens one file (protocol#314).
  `auth.mediaUrl(resourceId, checksum)` takes the place of
  `auth.mediaToken(resourceId)`, and `getMediaUrl` that of `getMediaToken` in
  `IGatewayOperations`, so a class of yours that implements it must have it.
  Each gives a `MediaUrl`. Its `url` is the whole address, where a caller
  joined the token to a path itself. Its `expiresInSeconds` is how long the
  address opens the file, counted from when it was asked for. The `checksum` is
  the one the file's `Representation` states. The gateway must be of the same
  Protocol: a `MediaTokenRequest` and a `GatewayMediaTokenClaims` now require a
  `checksum`, and a `MediaTokenResponse` an `expiresInSeconds`, so an earlier
  gateway's answer is refused. `service-texts` gains `gatewayMediaTokenClaimsChecksum`. The sdk
  conformance driver's `media-url` takes the place of its `media-token`, for
  Protocol's `sdk/wire/media-url`, and `ConformanceStepBackendBackend` gains
  `'address-opened'`.
- **Breaking:** `useMediaToken` and `mediaUrl` are gone from
  `@xynolog/react-ui`, and `useMediaUrl(client, id, checksum)` takes the place
  of the two (protocol#314). The type `UseMediaUrlResult` takes the place of
  `UseMediaTokenResult`. A caller passes the hook the `checksum` of the
  representation it shows, which for the display is
  `getPrimaryRepresentation(resource)?.checksum`, and gets `{ url, loading }`:
  `url` is the address to give an `<img>` or a player, as it is. Without a
  checksum nothing is asked, and there is no `url`. The address is renewed in
  time, one good for an hour after 55 minutes, and an ask that failed is made
  again ten seconds later.
- **Breaking:** `DownloadFileLink`, `BrowseView` and `AnnotateView` of
  `@xynolog/react-ui` have a `checksum` prop, which a program that mounts one
  must give (protocol#314): the `checksum` of the file the download link
  offers, or `undefined`, and then the link stays disabled. `ResourceViewer`
  and `ResourceViewerPage` read it from the resource.
- The content that `ResourceViewer`, `BrowseView` and `AnnotateView` of
  `@xynolog/react-ui` are given may be `undefined`: what could not be had, such
  as that of a picture with no address. They then show the type and its
  download, as for a type with no viewer. A text with nothing in it is `''`, and
  is shown. `ResourceViewerPage` gives its viewer `undefined` for a file with no
  address and for a text that could not be read, where it gave `''`. A program
  that mounts one of the three itself does the same: a PDF being annotated whose
  address is `''` now says that it failed to load, where nothing was shown. It
  mounts it once the content has come or could not be had, since `undefined` is
  not shown as loading.
- `mark.delegate` and `yield.delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a
  drop, an announcement was refused, or the queue let go of the job. An ask that
  failed and may yet be answered is made again after `jobAskAgainMs`.
- **Breaking:** the `jobStatusPollMs` of `ClientTiming` is `jobAskAgainMs`, and
  how long `createJobsStateUnit` waits to list again after a failure that may
  pass, as before (protocol#309).
- **Breaking:** `CHANNEL_FACTS` takes the place of `CHANNEL_SCHEMAS`, which gave
  a channel's `validate`; of `PERSISTED_EVENT_PAYLOADS`, which gave the
  `payload` of the `shape` of an event of the record; and of `CHANNEL_ATTRS`,
  `ChannelAttrs`, `channelAttrsOf` and `channelWrites`, which gave its
  `delivery`, and its `effect` as whether it `writes`. A channel that was
  `recorded` is one whose `shape` is a `storedEvent`.
- **Breaking:** the `result` and the `failure` of a `BusOperationSpec` are each a
  `BridgedChannel`, where they could be any `EventName`.
- `BRIDGED_CHANNELS` and `RESOURCE_SCOPED_CHANNELS` name the channels they did,
  in the order of the bus registry's event map.
- **Breaking:** `browse.resourceAnchoredText` reads the text from the resource's
  files, and never waits (protocol#307). It is one request, for the resource with
  `Accept: application/vnd.xynolog.anchored-text+json`, and the knowledge base
  chooses the text that was read from the display's present bytes
  (protocol#339). An answer is never `unknown`: a resource nobody has is a
  request that fails.
- `browse.resourceGraph` asks for the resource with
  `Accept: application/ld+json` (protocol#339). What it gives is the same.
- **Breaking:** `inMemoryContent`'s `getResourceGraph` fails as `not-found`, as
  its other reads of what nobody stored do. It made up a description of any
  resource it was asked for. A test that needs one passes its own `content`.
- `@xynolog/react-ui`'s `useResourceContent` reads a resource's display by its
  checksum, and reads it again when the resource has other content. The compose
  page reads what it clones by its checksum too.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `HeldYieldJob`'s `description` and the `params` of a
  `YieldJobDescription` are each a `GenerationJobParams` or an
  `AnchoredTextJobParams`, and a `yield` job's result may be an
  `AnchoredTextJobDone`. A `GenerationJobParams` states `yields`, which is
  `'resource'`, and is refused without it.
- **Breaking:** a filter of `yield` jobs has `params`, which say what the jobs it
  admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `engine` of a `WorkerEngineHealth` may be absent: a worker's
  engine that reads files for their text has no model. A `WorkerEngineConfig` is
  one of the two (protocol#308).
- **Breaking:** the text source of a media type whose text has to be read out of
  its bytes is `derived`, where it was `pdf-text-layer` (protocol#307), and the
  anchored text's own type, `application/vnd.xynolog.anchored-text+json`, is a
  `SupportedMediaType`.
- **Breaking:** an `ExtractionMethod` may be `transcribed`, a text somebody wrote
  out, and is no longer `text-passthrough` (protocol#307).
- **Breaking:** `textUnder` refuses a text with an item outside it, as
  `annotationOfSpan` does.
- **Breaking:** `@xynolog/core`'s `createFragmentSelector` and
  `parseFragmentSelector` are `pdfFragment` and `pdfRectangle`, and give and take
  the `FragmentSelector` itself, where they gave and took its value
  (protocol#329). `@xynolog/sdk` exports the two as well. `pdfFragment` throws a
  `RangeError` for a rectangle that no reader would find.
- `@xynolog/react-ui` reads a resource's anchored text when the resource's
  description says there is one, and again when it names another, on no timer.
  An image can be drawn on as soon as it is described, with no text asked for.
- `ResourceViewerPage` toasts nothing for a job that yields an anchored text,
  done or failed.
- **Breaking:** what shows a job in `@xynolog/react-ui` takes the job, and why it
  is followed no further, as a state unit's `job$` and `failure$` hold them
  (protocol#328). They are the `job` and `failure` of `DelegateProgress`,
  `DelegateShell`, `DelegateSection`, `HighlightPanel`, `CommentsPanel`,
  `AssessmentPanel`, `TaggingPanel`, `ReferencesPanel` and
  `UnifiedAnnotationsPanel`, in place of `progress`, `jobId`, `cancelled`,
  `ended`, `endedMessage`, `outcome`, `progressMotivation` and, but for
  `TaggingPanel`'s, `isDelegating`; and the `generationJob`, `generationFailure`
  and `onDismissJob` of `ResourceInfoPanel`, in place of its `isGenerating`,
  `generationProgress`, `generationJobId`, `generationOutcome`,
  `generationCancelled` and `onDismissProgress`. `delegatedJobControls` and
  `markJobControls` take the job too, and an `onCancel` resolves with a
  `JobReply`.
- **Breaking:** `DelegateProgress` takes `nameOf`, what somebody goes by, and
  `onOpenResource`, and its `translations` hold what it says of a job that waits,
  is held, is to stop or failed. `DelegateShell` takes the `session`, whose
  knowledge base knows those names, and so does `AnnotationHistory`.
  `HistoryEvent` takes `nameOf` (protocol#328).
- `ResourceViewerPage` bounds how long a resource may be asked for by the engine
  that writes least of those that who makes resources has, as `job.workers()`
  says (protocol#328).
- `ResourceViewerPage` toasts how a job ended once, from the job itself, and says
  so where a generation is done and made no resource (protocol#328).
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `no-last-event-id`. The client asks once more for what it holds of the
  resource, and resumes from there afterwards. It learns the same way of what
  was recorded while its stream was down, or while nobody observed the
  resource, where nothing had come on the scope before. That gap carries no
  `lastEventId`, so `lastSeenId` of a `BusResumeGap` is optional. `metadata`,
  a `BusResumeGapMetadata`, is new, and its `sequenceNumber` is the last event
  the gap stands for.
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
  `'language-not-taken'`. An SDK of 0.8.4 or earlier refuses a reply that says
  so.
- `formatLocaleDisplay` takes any language tag, and looks it up by the language
  it begins with (protocol#336): `en-US` is shown as `English (en-US)`, where
  it was shown as it stood. The tag is shown as it was stated, where it was put
  in lower case.

### Removed

- **Breaking:** `EmittableChannel`, which no emit took. Who may emit a channel
  is the `mayEmit` of its facts.
- **Breaking:** `ChannelDirection` and the `direction` of a channel, which
  nothing read.
- **Breaking:** `job.pollUntilComplete`, `JobPollOptions`, `JOB_POLL_MS`,
  `JOB_POLL_TIMEOUT_MS` and the `jobSilenceMs` of `ClientTiming`
  (protocol#309). `mark.delegate` and `yield.delegate` give a job's end when it
  comes, and `createJobsStateUnit` each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `job.queued$`, `job.progress$`, `job.complete$` and
  `job.fail$`, with `JobEvent`, `JobCompleteCommand` and `JobFailCommand`;
  `GenerationStallError`, `deriveStallDeadlineMs` and `job.stalled`, of
  `JobErrorCode`; the stall deadline of a generation, with
  `GENERATION_STALL_FLOOR_MS`, `GENERATION_STALL_PER_TOKEN_MS` and
  `GENERATION_STALL_ASSUMED_TOKENS_COUNT`, and `DELEGATE_SILENCE_MS`; the
  guards `isReportedJobResult`, `isMarkJobResult` and `isYieldJobResult`; and
  `willRetryAfter`, for the dispatcher alone decides whether a job is tried
  again. `job.announce$` gives each job as it stands.
- **Breaking:** the realm's role `xynolog-worker` (protocol#328): the queue asks
  who a worker is, and for no role.
- **Breaking:** the recorded event `job:started` with its `JobStartedPayload`,
  and the `requestParams` and `annotationId` of a `JobProgress` (protocol#328).
- What `ResourceViewerPage` toasted when nothing was heard of a job for some
  minutes (protocol#328).
- **Breaking:** `@xynolog/sdk`'s `parseDiscoveryDocument`, `httpDiscovery`,
  `textDiscovery`, `subscribeDiscovery` and `DiscoveryTransport`, and
  `@xynolog/react-ui`'s `useKBDiscovery` over them (protocol#317). They read
  the document a launcher wrote of the knowledge bases it manages, for
  Xynolog's web app, and both are gone. The document's types leave
  `@xynolog/core` with them: `DiscoveryDocument`, `DiscoveryState`,
  `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so do
  `ClientDiscoveryAbsent`, the table of those reasons, `DISCOVERY_URL_PATH` and
  `DISCOVERY_INTERVAL_MS`. What a launcher manages is its control API's to say,
  in a `KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317), of `ServiceRole` and
  of a `SettingsPathParams`' `document`, and its stack document's types,
  `Browser` and `BrowserSpec`. A launcher released before this still names the
  role in its status, so a program that reads one moves with its launcher.
- **Breaking:** the styles of 16 classes that `@xynolog/react-ui` renders
  nowhere, kept for Xynolog's web app: `xynolog-panel-divider`, `-footer`,
  `-hint`, `-item`, `-item--clickable`, `-item--selected`, `-label`, `-text`
  and `-text-secondary`; `xynolog-panel__login-form--pulsing`;
  `xynolog-session-box`; `xynolog-signout-button`; `xynolog-toolbar-panels` and
  `xynolog-toolbar-panels__content`; and `xynolog-user-panel` and
  `xynolog-user-panel__title`, with `styles/panels/user-panel.css`.
- **Breaking:** four screens of `@xynolog/react-ui` that only Xynolog's web app
  showed: `EntityTagsPage`, with `createEntityTagsStateUnit` and
  `EntityTagsStateUnit`; `RecentDocumentsPage`; `TagSchemasPage`, with the
  `TagSchema` it exported again, which is `@xynolog/sdk`'s; and the sidebar
  `SimpleNavigation`, with `SimpleNavigationItem`. The types of their props go
  too, and their styles: `xynolog-simple-nav`, every class of
  `xynolog-entity-tags`, `xynolog-recent-docs`, `xynolog-schema` and
  `xynolog-schema-domain`, and five that nothing else renders,
  `xynolog-card-grid--two-columns`, `xynolog-icon--inline`,
  `xynolog-nav-section__header-button`, `xynolog-tag--info` and
  `xynolog-tag--rounded-md`. The package needs `@heroicons/react` no more.
- **Breaking:** parts of `@xynolog/react-ui` that no app of Xynolog's uses and
  no page of the docs names: the components `ComposeLoadingState`,
  `ImageViewer`, `ResourceDiscoveryPage` and `ProtectedErrorBoundary`, whose
  place `ErrorBoundary` takes; `createDiscoverStateUnit` with
  `DiscoverStateUnit`, and `createResourceLoaderStateUnit` with
  `ResourceLoaderStateUnit`; the hooks `useDebounce`, `useDebouncedCallback`,
  `useKeyboardShortcuts`, `useDoubleKeyPress`, `useIsTyping` and
  `useRovingTabIndex`, with `getShortcutDisplay` and `KeyboardShortcut`;
  `ImageURLSchema` and `sanitizeImageURL`; and the type `NavigationItem`. The
  types of the components' props go too, and the styles that nothing else
  renders: every class of `xynolog-protected-error-boundary` and
  `xynolog-image-viewer`; `xynolog-card__empty`, `xynolog-card__empty-button`
  and `xynolog-card__empty-text`; `xynolog-loading-state-compose` and
  `xynolog-loading-state-wrapper`; and `xynolog-page__loading` and
  `xynolog-page__loading-text`. The package needs `react-error-boundary` no
  more.
- **Breaking:** the "Moderate" link of `@xynolog/react-ui`'s `NavigationMenu`,
  with the divider above it, `xynolog-navigation-menu__divider`, and the route
  it led to, `RouteBuilder`'s `moderate`: the package has no page for it any
  more. The menu holds one link, to the knowledge page, and asks its `t` for
  the text `know` alone.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): the route `getResourceJsonLd` of `gatewayRoutes` and
  of `archivistRoutes`, `gatewayResponseHeaders`' `link`, and
  `archivistMessagesHttpJsonldNotFound` of `service-texts`. A resource's own
  address gives its description to who asks for `application/ld+json`, by
  `getResourceRepresentationAsLdJson`.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `AnchoredTextEntry` and the other types of an entry, its
  stamp and its write; the reason `unknown` for a text's absence;
  `ANCHORED_TEXT_REASK_MS` and `GENERATED_TEXT_ASKS_COUNT`; the channels
  `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfsAtOnce` and
  `anchoredTextDir` of the services' settings; the functions of `service-texts`
  for what is gone; and the span `content.get_anchored_text`.

### Fixed

- A resource's bytes, read whole, whose connection is lost part way fail as
  `unavailable`, and are on `errors$`. They failed with the runtime's own
  `TypeError`, and nothing was reported.
- A shape drawn on a picture is counted in that picture's own size. Where
  `SvgDrawingCanvas` was given another resource's picture, a shape drawn before
  that one had loaded was counted in the size of the one before it, and one that
  loaded late left its size on the next.
- A `Bus.request` whose emit is refused leaves nothing waiting. Its deadline's
  timer and its reply subscriptions ran on until the deadline, and a Node
  process that had nothing else to do waited for them.
- No number in the `viewrect` of an annotation on a PDF is written with an
  exponent, which no reader takes. A very small one was written as `5e-7`, and
  the annotation was then shown nowhere.

## 0.8.4

### Added

- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- `Bus.request` takes an optional `trace` after `signal`: a held job's trace,
  which the request is sent in unless the active span is of that trace. A
  held job's `mark:commit`, and the question an unacknowledged commit asks,
  are sent in the job's own trace (WORKER-CONTRACT T1), as its other messages
  are.
- `sendingTrace`: the trace a message given a held job's trace is sent in,
  which every transport sends it in. It is the active span when that span is
  of the job's trace, and the job's trace otherwise.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `ConformanceHeldJob`, with its `description` of either verb:
  the job a worker driver's claimed line reports (protocol#184), every member of
  `HeldJobRecord` and the held job's `description`.
- `@xynolog/core/protocol-data`: a loader for everything Protocol prints
  that a test reads, each given the root the printed tree is laid at. Each
  table is read into the type the SDK already has of it or, for a table it
  has none of, a type written from the table's model, and a file that does
  not read as its table's model throws. Each schema is read by its `$id`,
  each OpenAPI document and each case of the sdk and worker suites as the
  JSON it is; `TABLES`, `SCHEMAS`, `SDK_SUITE` and `WORKER_SUITE` list them.
- `createSvgSelector` and `SvgShape`: the markup of an image's SvgSelector
  that finds a rect, a circle or a polygon, of any numbers, each written as
  the shortest decimal that reads back as it, as Protocol's
  `annotations/region-cases.json` writes one.
- `readJson`: text read as JSON as every reader of a body, a kept value or a
  token's claims reads it, throwing a `SyntaxError` for text that is no
  JSON, a number past the greatest finite double among it; and `pastDouble`,
  the way to the first such number a parsed value holds, which the stream
  names in its refusal of a frame.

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
  kind of id. `kbDid` returns a `KbDid`, the type `LibrarianHealth`,
  `SmelterHealth` and `WeaverHealth` take for `kb`, where it returned a
  `string`, and throws a `TypeError` for a domain no did can hold. `isKbDid`
  asks the kind's rule. `ConnectionIdentity.did` is a `KbDid`. Protocol
  d4dc079 (protocol#198) types the rest of a knowledge base's DIDs as `KbDid`
  too: `NewKnowledgeBase.did`, and so `KnowledgeBase.did`, `Expected.did`,
  `expectedDid` in `BeginAuthorizationOptions`, `SignedIn` and
  `PendingAuthorization`, `KbReadVerdictConflict.observedDid`,
  `KbIdentityConflict.expectedDid` and `observedDid`, and the launcher's
  `DiscoveredKB.did` and the `did` of `CodespaceRoot`, `LocalRoot` and
  `KnowledgeBaseStatus`.
- `deriveViews` returns the generated `KnowledgeGraphViews`, of
  `GraphConnection`s and `GraphCiter`s, and `GraphViews` is gone. Each
  connection's and citer's `resourceId` is a `ResourceId`, so `deriveViews`
  throws a `TypeError` on a citer or a connection's target that is no
  resource's id.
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
  `ConformanceHeldJob`, not `HeldJobRecord`: a worker driver's claimed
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
  `@xynolog/core/protocol-data`'s `BusRegistryTable` gains `mayEmit`,
  `annotationsRegionCases` reads the new table, `service-texts` gains
  `gatewayMessagesMessagesNotEmitted` and
  `gatewayMessagesMessagesEmitForbidden`, and `ChannelAttrs.writes`'s doc no
  longer calls its domain the emittable set. What the SDK sends does not
  change.
- The SDK's tests read Protocol's tables, schemas and conformance cases
  through `@xynolog/core/protocol-data`, from the printed tree the test
  configuration names once, and the generated case-data modules under each
  package's `src/__tests__/cases/` are gone. A conformance case is named by
  its name in its suite, not its file.
- `parseSvgSelector` reads an SvgSelector's markup as SVG draws it, as
  `annotations/region-cases.json` states: the first rect, circle or polygon
  in the markup, each attribute by its whole name, in either quote and with
  white space around its `=`, and a missing `x`, `y`, `cx` or `cy` as 0. It
  returns null for a shape SVG draws nothing of (a width, height or `r` that
  is missing or not above 0, a polygon of fewer than three points) and for a
  value that is no number. It read `rx` as `x`, a missing width as 0,
  `"12abc"` as 12, and a rect before a circle that came first.
- `parseFragmentSelector` reads a FragmentSelector's value as
  `annotations/region-cases.json` states: each parameter by its whole name,
  the first of one given twice, `page` a whole number from 1 and `viewrect`
  exactly four numbers. It read `xpage=3` as page 3, accepted page 0, and
  read a viewrect of five numbers by its first four.
- **Breaking:** off the stream, as Protocol's transport contract now
  states, a received number whose text rounds past the greatest finite
  double (`1e400`, `-1e400`, an integer of 400 digits,
  `1e9223372036854775808`), wherever it is and whether or not a schema names
  its member, is no JSON, as a raw character below U+0020 in a string
  already was. Every reader now reads
  through `readJson`: a response's body is refused as `it is malformed`, a
  refused response's body is kept as its text, an issuer's answer is none, a
  kept cache document or a stream's kept places keep nothing, a kept
  session, knowledge base list, per-knowledge-base value or
  `useLocalStorage` value is none, a discovery document is absent
  `not-json`, and a token whose claims hold one has no claims and no `exp`.
  Each read such a number as an infinity: a body's `number` member, a kept
  entry's value and a device grant's `expires_in` were held as one, and a
  discovery document's `version` was refused as `unsupported-version`. The
  sign-in store's file that holds one throws the `SyntaxError` a file that
  is no JSON throws, not an `Error` of its own.
- **Breaking:** an annotation whose body holds a whole number past 2^53 in
  magnitude (`9007199254740993`, `9007199254740994`, 2^63, `1e21`) is
  refused, as `annotations/id-cases.json` now states: the id an annotation
  is built with throws a `RangeError` for one, a `bigint` or a `number`,
  where it wrote a `number`'s digits as `JSON.stringify` does (`1e+21`)
  and threw `JSON.stringify`'s `TypeError` for a `bigint`. A `number` that
  is not whole (`1.5`), which the rule states no way to write, throws a
  `RangeError` too, where it was written as `JSON.stringify` writes it. A
  whole number from -2^53 to 2^53 is written as its digits as before.
  No builder's body holds a number, so no builder is refused.
  `AnnotationsIdCasesCasesItem` of `@xynolog/core/protocol-data` is now
  `AnnotationsIdCasesDerived` or `AnnotationsIdCasesRefused`. A table's
  values are as they were, each number the double `JSON.parse` reads.
- **Breaking:** Protocol 88fd682 (protocol#221): an account has one token in
  a process. `ServiceToken.token()` takes no `{ renewed }`: it gives the
  token held until it is due, and a new grant after.
  `ServiceToken.renew(refused)` is what renews it: it gives the token held
  when that is not `refused` and not due, and makes a grant otherwise. Both
  take their turn after any grant under way, so whoever waited on a grant is
  given what it brought and makes none of its own. `startAgentSession` is
  given the account's `ServiceToken` as `service`, where it was given its
  `credential` and made one of its own, so the process's other clients of the
  account ask the same one; its `fetch` and `timing` are the gateway's alone,
  the issuer being asked with the `ServiceToken`'s. It renews its token, on
  its schedule and when the gateway refuses it, by naming the one it holds,
  where it had a grant made at once. So an agent and another client of its
  account sign in on one grant, and a token that falls due, or that both are
  refused, is renewed for both by one, as Protocol's clock cases
  `sharedAccountToken` and `refusedAccountToken` hold.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Neo4jUri` is new: the type of `Neo4jGraphConfig`'s `uri` and of a knowledge
  base's external graph store's, each a string before. `NeptuneGraphConfig`
  and `GraphConfig`'s Neptune variant are gone, and Protocol's graph codec
  cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `graphStoreCases` reads Protocol's new
  `graph/store-cases.json`, what a graph store answers after a history of
  writes, as `GraphStoreCasesTable`. No SDK reaches a graph store, so the SDK
  runs none of its cases. protocol#223 and protocol#224 change nothing the SDK
  holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `tables['WorkerMessages']`'
  `factory` is new, of `WorkerMessagesFactoryItem`: the refusals of the
  factory that makes an engine's client. So are its `said`, of
  `WorkerMessagesSaidItem`, and its `stopDetails`, of
  `WorkerMessagesStopDetailsItem`: the words an Anthropic refusal's `{said}`
  and a withheld answer's `{why}` are made of. `LIBRARIAN_MESSAGES`, typed
  `tables['LibrarianMessages']`, holds the words of the Librarian's refusals
  to start. `INFERENCE_PROVIDER_KEYS`, typed
  `tables['InferenceProviderKeys']`, says of each provider, by its name,
  whether it takes a key (`always`, `where-set` or `never`) and what it is
  called, each an `InferenceProviderKeysProvidersValue` whose `key` is an
  `InferenceProviderKeysProvidersValueKey` and whose `called` is a text.
  `librarianMessages` and `inferenceProviderKeys` read the two tables from
  Protocol's tree. `service-texts` gains a function for each new text: the
  factory's, such as `workerMessagesFactoryKeyRequired({ called })`; the
  Librarian's own refusals to start, `librarianMessagesBoot*`; the Worker's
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
  `WEAVER_MESSAGES`, typed `tables['WeaverMessages']`, holds the Weaver's, and
  `weaverMessages` reads it from Protocol's tree. `service-texts` gains a
  function for each placeholder of a logged field, `weaverMessagesLogged*`,
  such as `weaverMessagesLoggedRebuildMalformedFieldsError({ fault })`.
  `@xynolog/core`'s `said` is generated from Protocol's new
  `client/fault-words.json`, word for word what it was. The package types no
  table of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `gather.referencedBy` takes filters, a `ReferencedByFilters` of
  `motivation`, `offset` and `limit`, after the resource, and none where it is
  left out, and answers a `CacheObservable` of the whole
  `GetReferencedByResponse`, where it answered the list of them all. A page has
  50 of them where no limit is stated, and 100 at most, and its `total` counts
  them all. The live query is kept per resource and filters, and an event that
  asks again for what refers to a resource asks again for each page of it held.
  The `browse_related` tool takes `limit` and `offset`, and answers `total`,
  `offset` and `limit` beside its page. A `GatheredContext` states the most
  nodes, edges, related texts, similar passages, suggested references and
  entity types it holds: one with more is refused as malformed, as is any
  object with more members than its schema's `maxProperties`, which the SDK now
  reads. In `@xynolog/react-ui`, `ReferencesPanel` and
  `UnifiedAnnotationsPanel` take that page, or null until it arrives, as
  `referencedBy`, where they took the list, and the panel's count is the page's
  `total`. The resource viewer page's state unit holds the same.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `service-texts` gains a function for each new
  text: its three errors, such as
  `workerMessagesErrorsPdfUncompiled({ said })`, what is said of a compile that
  was ended, and the fields of its logged rows. `PDF_COMPILE_TIMEOUT_MS` is how
  long one run of the `typst` program may go on. The worker's prompt cases hold
  a prompt that asks again for a PDF whose source did not compile, with what it
  hands back (`WorkerPromptCasesRepair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `tables['LibrarianMessages']` gains
  `logged`, and `service-texts` a function for each text a row fills, such as
  `librarianMessagesLoggedTextScoresFieldsResources({ resources })`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `serviceEnvironmentBootRefusalsRefusalsInvalid` of `service-texts` writes
  that line, and its last parameter is `fault`, where it was `members`: what
  `@xynolog/core`'s `said` says of the document's first fault, in place of a
  line for each way the document is not its schema's. The functions that wrote
  those lines are gone: `serviceEnvironmentBootRefusalsMembersMissing`,
  `serviceEnvironmentBootRefusalsMembersUndeclared`,
  `serviceEnvironmentBootRefusalsMembersOther`, `workerMessagesReasonsMissing`
  and `workerMessagesReasonsOther`. So are `workerMessagesBootInvalid` and
  `librarianMessagesBootInvalid`:
  `serviceEnvironmentBootRefusalsRefusalsInvalid` writes a Worker's refusal,
  given `worker` and `WorkerConfig`, and a Librarian's, given `librarian` and
  `LibrarianConfig`. The types `ServiceEnvironmentBootRefusalsMembersItem` and
  `WorkerMessagesReasonsItem` are gone with `members` of
  `tables['ServiceEnvironmentBootRefusals']` and `reasons` of
  `tables['WorkerMessages']`. The table of the shared refusals lists the
  Smelter among its `services`, and the Weaver's `boot` has the rows `unnamed`,
  `unreadable`, `not-json`, `invalid` and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `service-texts` gains a function for each
  text a row fills, such as `workerMessagesLoggedClaimDeclinedFieldsDomain`.
  `INFERENCE_TIMEOUT_MS` is how long a worker gives one generation, and
  `INFERENCE_HEARTBEAT_MS` how often it says again where a detection stands
  while it awaits one.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `service-texts`, `workerMessagesErrorsRefused` is the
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
  `providers` in `tables['InferenceProviderKeys']` are each an inference
  provider, any string before.
- Protocol ce5d8f8 (protocol#245): `inferenceDriverCases` reads Protocol's new
  `inference/driver-cases.json`, what a driver of Google, OpenAI or Together
  sends and how it reads each answer, as `InferenceDriverCasesTable`. No SDK
  calls a provider, so the SDK runs none of its cases.
  `ServiceTelemetryTelemetryMetricsItem` gains `unit`, what a metric's values
  are in. `INFERENCE_LIMITS_TIMEOUT_MS` is how long a service asked for its
  engines' limits waits for what a provider says of one.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. `RETRY_RULES.job` is the
  rule that says so, and it answers that the status is worth another attempt,
  where it answered that it was not.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `LibrarianHealth` requires `stream`, `stores` and
  `models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `LibrarianStoreAsked` and
  `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256): `librarianMessagesBootSchemaUnheld` is a
  Librarian's refusal to start with a model that holds no reply to a schema.
  `INFERENCE_SCHEMA_TIMEOUT_MS` is how long one that starts waits to learn
  whether its models hold a reply to a schema. `LIBRARIAN_PLACES` is
  `librarian/places.json`, how many requests of a channel it answers at once
  and how many wait, and `librarianMessagesFailuresBusy` is what it says to one
  more. The other messages it logs of its own have a function for each text
  they fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `identifiersLinkCases` reads Protocol's new `identifiers/link-cases.json`,
  how a link to a knowledge base, a resource or an annotation (`xyno:` and the
  knowledge base's DID, then `/resources/<id>`, then `/annotations/<id>`) is
  written and read, as `IdentifiersLinkCasesTable`. The SDK writes and reads no
  link yet, so it runs none of its cases.
- Protocol 1e7bd6e (protocol#257): `InferenceLimits`' `contextTokens` is the
  most input a model takes, which is its window but for a model of OpenAI's or
  Together's that the model catalogue says reads less.
  `InferenceDriverCasesModelsValue` gains `maxInputTokens`, the most input a
  case's model reads, where the case states it.

### Removed

- `createRectangleSvg`, `createCircleSvg` and `createPolygonSvg`:
  `createSvgSelector` writes each shape, of the numbers it is given. The
  rectangle's took two corners, and wrote a width and height it subtracted,
  so it could not write every rectangle exactly.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- A held job sends every message in its own trace whether or not a tracer is
  installed (WORKER-CONTRACT T1). A job handed over in no trace has an
  unsampled trace begun for it. Its `job:start`, progress, checkpoints and
  settling were sent in no trace where no context manager carried that trace.
  They are now sent in it unless the active span is of that trace, which is
  kept, so the worker's own spans for the job still nest. Code that sends
  them from a span of another trace, or from none, sends them in the job's
  trace. An emit given a trace begins its `bus.emit` span in that trace, so a
  tracer that records the span does not put it in a trace of its own. To carry this,
  `ITransport.emit` and `BusPrimitive.emit` take the trace as an optional last
  argument; `Bus.emit` is unchanged. A held job's commits are sent in its
  trace the same way, through `Bus.request`'s new `trace`.
- An upload of a held file opens the file and reads its first bytes before
  each sending's request is made. A file whose size changed since the upload
  began fails the upload with no second request.

## 0.8.3

### Added

- `@xynolog/core` exports the texts a service or the launcher validates
  against, each JSON as Protocol states it (`schema-texts`). `GATEWAY_OPENAPI`
  and `ARCHIVIST_OPENAPI` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `SERVICE_SCHEMAS` is the component schemas and the
  services' own, as JSON Schema draft 7. `CONTROL_SCHEMAS` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `STACK_SCHEMAS` is the same for a stack document, and
  `STACK_KIND_SCHEMAS` gives the `$id` of each kind's schema, with the project
  file's by its title.
- `CONTROL_METHODS` states each method's `paramsSchema` and `resultSchema`, and
  `CONTROL_NOTIFICATIONS` each notification's `paramsSchema`: the `$id` of each
  schema it is read against. `CONTROL_ERROR_DATA_SCHEMA` is the error data's.
- `ARCHIVIST_CONNECT_SECONDS` and `ARCHIVIST_READ_SECONDS` (`@xynolog/core`):
  how long a caller waits for the Archivist, its document's
  `x-xynolog-limits`.
- `MCP_TOOLS` (`@xynolog/core`): every tool `xynolog mcp` serves, in the order
  `tools/list` gives them, each an `McpTool` with its name, title,
  description, the client methods it calls, its `readOnlyHint` and
  `destructiveHint`, and its input and output schema as JSON text. `output` is
  absent where the tool answers in text alone.
- `McpTools` and its parts (`@xynolog/core`), the type of Protocol's
  `mcp/tools.json`.

## 0.8.2

### Added

- `codeVocabularies` (`@xynolog/core`), each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `CONTROL_SERVICE_GROUPS` (`@xynolog/core`), Protocol's
  `control/service-groups.json`: the group each service role is in, as `xynolog
status` shows them together and `--group` starts and stops them, each group's
  roles in the order status reads them.
- `binaryText` and `binaryOf` (`@xynolog/core`): a `Binary`'s text in JSON, the
  standard base64 of its bytes, padded, as Protocol's `json/binary-cases.json`
  states, which every SDK runs; `binaryOf` refuses, as `undefined`, a text no
  bytes are written as.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `LIBRARIAN_FOLLOWED`, `SMELTER_APPLIED` and `WEAVER_FOLDED`, and
  the messages more than one service logs are `SERVICE_TELEMETRY_MESSAGES`. A
  confirmed knowledge base is logged from that shared row, so
  `serviceTelemetryMessagesLoggedConfirmedFieldsDomain` and its `did` beside
  it take the place of `workerMessagesLoggedConfirmedFieldsDomain` and its
  `did`. The logger's simple line states its {message}, so
  `serviceTelemetryLogLinesLoggerSimple` fills it.
- `@xynolog/core` exports a function for each text of the services' tables
  that is filled (`service-texts`), beside the tables. It takes the text's
  placeholders as the members of one object, so a call that leaves one out,
  or names one the text has not, fails its type check:
  `archivistMessagesRefusalsUnassignedJob({ channel, jobId, resourceId })`.
  An event file's number is written in the table's `digits`.
- `@xynolog/core` names every component schema of the gateway's spec as a
  type of its own (`Annotation`, `ResourceDescriptor`, `GatheredContext`,
  …), generated with the rest of `types.ts`, where the SDK named some 70 of
  them by hand as `components['schemas']['X']`.
- `@xynolog/core` names each record Protocol states in its tables as a type
  of its own too (`Envelope`, `SignedIn`, `ChannelName`, …), generated in
  `types.ts` beside the component schemas, where the SDK named some 50 of
  them by hand as `records['X']`.
- `@xynolog/core` exports `heard(channel, frame)`, Protocol's `bus.heard`
  (protocol#156): what a typed read of `channel` gives for one frame its
  transport carried. A program that reads several channels as one stream, in
  the order they were delivered, reads each frame as its channel's with it.
  A refusal that names another channel throws a `TransportError` coded
  `error`.
- `Bus.answer(operation, asked, handle)`, Protocol's wire `answer`
  (bus/answer-cases.json): a service answers one request of an operation, as
  `frames` or `heard` read it, under its correlation id. What `handle`
  resolves with goes on the result channel. A `CommandError` it rejects with
  goes on the failure channel as it is, and an `Error` as a `CommandError` of
  its message alone; either states again what the failure names
  (`FAILURE_NAMES`) as the request states it. A refusal is never handled: it
  is answered on the failure channel naming its first fault, when it has a
  correlation id and states what the failure names. `handle` runs in the
  trace the request was delivered in, which `@xynolog/observability`
  continues through core's new `setTraceContinuation`. `answer` rejects with
  the send's error.
- `@xynolog/core` exports `PERSISTED_EVENT_PAYLOADS`: each persisted event
  type and the component schema of the payload it carries, as the other
  SDKs offer a recorded event's payload by its channel.
- A live query's `invalidate()`: its key is out of date, and the cache asks
  the service again at once, keeping what it holds visible until the answer
  comes (`client.browse.annotations(id).invalidate()`).
- `@xynolog/react-ui/test-utils`' `createTestXynologWrapper` takes the
  content transport its client reads through (`TestStack`), as
  `createTestSession` does.
- `base64url` and `sha256` in `@xynolog/core`: unpadded base64url (RFC 4648
  section 5) and SHA-256 (FIPS 180-4). `@xynolog/sdk`'s session layer makes
  a person's key and a sign-in's PKCE values with them, where it kept a
  second copy of each.
- `membersOf` in `@xynolog/core`: the names of the members a schema states,
  read from the generated table.
- `JobEventKind`, Protocol's kinds of a delegation's event. Each `JobEvent`
  branch's `kind` is held to it.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `@xynolog/core` exports the keys a registry and its sessions keep what
  they keep under, generated from Protocol's `session/stored.json`:
  `STORAGE_KEY`, `ACTIVE_KEY`, `OPEN_RESOURCES_BY_KB_KEY`,
  `LAST_VIEWED_RESOURCE_BY_KB_KEY`, `PENDING_AUTHORIZATION_KEY`, the
  prefixes `SESSION_KEY_PREFIX`, `LAST_EVENT_ID_KEY_PREFIX` and
  `CACHE_KEY_PREFIX`, `WHOLE_KEY`, and a kept query's document's version,
  `CACHE_DOCUMENT_VERSION`. The SDK makes its keys and documents of them;
  `@xynolog/sdk`'s `cache-persister` module no longer states the version.
- `ServiceEnvironmentVariable`: every environment variable a Xynolog service
  reads, beside its configuration document, by its name
  (`ServiceEnvironmentVariable.XYNOLOG_BUS_LOG`). The bus log reads its
  variable by it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- The launcher's control API: `CONTROL_METHODS` and `CONTROL_NOTIFICATIONS`
  (each method's params and result, whether it runs alone and what it sends,
  each notification's params, by their schemas), `CONTROL_API_VERSION`,
  `ControlParams<M>`, `ControlResult<M>`, `ControlNotificationParams<N>`,
  and the control codes, `ControlErrorCode`. A control error's data is
  `ErrorData`.
- The tables the services keep to, each its JSON typed as its own schema
  (`records['ServiceEnvironmentVariable']`, …), and `SERVICE_TABLES`
  holding each by its file: the variables each service reads and its boot
  refusals, its telemetry and log lines, each service's messages, the job
  budgets and storage, the reply bounds, the embedding requests, the
  worker's and the Librarian's answer formats, the gateway's media token and
  response headers, and the Archivist's layout and default entity types
  (`SERVICE_ENVIRONMENT_VARIABLES`, `JOBS_BUDGETS`, `GATEWAY_MESSAGES`, …).
  The Archivist's routes, `archivistRoutes`.
- `storedSessionOf(clientId, issuer, tokens)`: what is kept of a sign-in.
- `httpEndpointOf(address)`: the HTTP endpoint a gateway's address names,
  the inverse of `kbGatewayUrl`.
- `busLogTagOf(line)` and `BUS_OPS`: a bus-log line's tag, read back.
- `ResourceRepresentation` and `ResourceRepresentationStream`, what
  `browse.resourceRepresentation` and `resourceRepresentationStream` answer.
- `@xynolog/react-ui` exports `renderAgentLabel`, `renderAgentLabels` and
  `creatorName`.
- `@xynolog/observability` names each span and metric of the SDK telemetry
  table (`SPAN_CONTENT_GET`, `SPAN_BUS_EMIT`, `METRIC_XYNOLOG_BUS_SENT`, …,
  and `TELEMETRY_CHANNEL`, what stands for the channel in a span's name), and
  the transports name their spans and their count by them.
- `ClientTiming` and `TransportTiming`, which `@xynolog/core` and
  `@xynolog/sdk` export: the timing a caller may set of a client and of an
  HTTP transport, each member the entry of Protocol's `client/timing.json` of
  its name. `DEFAULT_CLIENT_TIMING` and `DEFAULT_TRANSPORT_TIMING`, from
  `@xynolog/core`, hold the table's values.
- `XynologClient.fromHttp`, `XynologSession.fromHttp` and
  `XynologSession.fromKept` take `clientTiming` and `transportTiming`, and
  `createHttpSessionFactory` takes both in a second argument, after `fetch`.
- `controlRpcCodes` and `ControlRpcCode`, each code of
  `control/rpc-codes.json`, and `controlErrorCodeAnswers`: the JSON-RPC code
  each control error code is answered with, and whether a request it failed is
  worth sending again, generated from `control/rpc-codes.json` and
  `errors/codes.json`.
- `@xynolog/sdk` exports what each public option is when its caller leaves
  it out (`BROWSE_FILES_DIR_PATH`, `GATHER_RESOURCE_DEPTH`,
  `MATCH_SEARCH_LIMIT`, …), generated from `client/option-defaults.json`.
- `heldOf(source, signal, onReleaseFailure)` in `@xynolog/core`: a source
  the SDK opens, read whole into a `Blob` and held to the length it states,
  its opening released however the reading ends. `sourceFailure` and
  `releaseFailure` are the `TransportError`s coded `error` that an upload's
  source fails with and that releasing an opening of it fails with. The HTTP
  transport and `inMemoryContent` read a source and fail it by them.
- `recordedTrace(received)` in `@xynolog/observability`: the trace a frame
  that arrived in no trace is delivered in, read in `received`, the span it
  was received in. It is that span's trace when the installed tracer records
  it, written as W3C trace context whether or not OpenTelemetry propagation
  is set up, and none otherwise, never an unrecorded span's ids.
- `EventBus.emitFrame(channel, frame)`: the bus's one write path, which
  publishes a frame as it is, its envelope and its trace as given. `emit`
  publishes through it a frame of this process, which has no trace, and a
  transport's bridge publishes through it the frames its stream delivered.
- `beginTrace()` in `@xynolog/observability`: the trace of a held job whose
  claim's reply was delivered in no trace (WORKER-CONTRACT T1), a fresh one,
  unsampled (`-00`), of ids from a cryptographic random source, never the
  active span's. It begins no span, and is written as W3C trace context
  whether or not OpenTelemetry propagation is set up.
- `continuedTrace(carried)` in `@xynolog/observability`: the trace of work a
  frame that arrived in `carried` hands over. It is the trace of the span the
  frame was received in when the installed tracer recorded it in `carried`'s
  trace, and otherwise `carried` as it was written, whatever propagation is
  set up.
- A held job's `description`: its params as the worker read them, as its
  verb's schema (WORKER-CONTRACT R3), without the members of `JobParams` the
  dispatcher adds. Its type is its verb's, `MarkJobParams` for a `mark` job
  and `GenerationJobParams` for a `yield` job, as the surface's `heldJob`
  names them by `jobType`. A test holds it to every job a worker case has
  its worker hold, read from the generated corpus of Protocol's cases.
- `busLogLinger(channel)` in `@xynolog/core`: the bus log's LINGER line, the
  head `service-telemetry/log-lines.json` writes and its `lingerNote`. The
  HTTP transport writes it for a frame a retired connection delivered, where
  it wrote the line by hand.

### Changed

- **Breaking:** Protocol 716b8d1 (protocol#170): a typed read reads past a
  member an object's schema does not name, where the schema names members and
  says nothing of others (states no `additionalProperties`), at any depth, in
  each part of an `allOf` and in the branch of a union the value is: what
  `Bus.frames`, `Bus.heard` and a request's reply give holds it not, where it
  held every member the frame carried. So do a gateway answer's body as its
  operation declares it, a claimed job's params and the discovery document,
  which are read as every typed read reads (`readOfShape`, which
  `@xynolog/core` now exports), so a code none of a member's recognized codes
  is read as absent in them too, where they were held to their schema and
  kept whole. An object whose schema names no member holds whatever members
  it is given, and one whose schema or a part of it allows other members
  (`additionalProperties` true, or a schema) keeps them, as `ScoredResource`
  keeps every member `ResourceDescriptor` allows. The table
  (`required-schemas.ts`) states the names as `held`.
- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord.service` and `LogsFollowResult.services` hold them.
- **Breaking:** the gateway's headers are two groups, those its operations are
  asked with (`gatewayRequestHeaders`) and those they answer with
  (`gatewayResponseHeaders`), in place of `gatewayHeaders`.
- **Breaking:** a `Binary` is a `Uint8Array`, the bytes read whole, not a
  `Blob`: a `ResourceRepresentation`'s `data`, as `getBinary` and
  `browse.resourceRepresentation` answer, is read with no `await`.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  The HTTP transport's stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `malformed` at the member that holds
  it, where it delivered the frame with the number read as `Infinity`. The
  member is named as any fault's is, an array adding no step
  (`payload.items.share`). A fault of the frame's own is found first, and
  of two such numbers the first the line holds. The refusal goes to the
  channel's readers with no payload, and a request awaiting the frame's
  correlation id fails at once. `1.7976931348623157e308` is delivered.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an
  `attempt`, a page, a format version, a sequence number or a `limit` below
  1; a `RequestId` below -(2^53 - 1). A status a failure or a conformance step states is typed
  `HttpStatus`, where it was `number`.
- Each generated module opens with the banner the other SDKs' generated
  files carry, `// Generated from …; do not edit.` and the writer that
  writes it again, where it opened `// ⚠ GENERATED FILE — do not edit.`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- **Breaking:** five types take the name of the component schema that types
  them: `HealthCheckResponse` is `HealthResponse`, `UserInfo` is
  `UserResponse`, and `JobCompletion`, `MarkJobCompletion` and
  `YieldJobCompletion` are `JobCompleteCommand`, `MarkJobCompleteCommand`
  and `YieldJobCompleteCommand`.
- **Breaking:** `@xynolog/core`'s frame with a channel's typed payload,
  `BusFrame<T>`, is `Frame<T>`, as Go, Python, Rust, Kotlin and Haskell name
  the frame a transport delivers. `BusFrame` is the component schema's own
  type, which the hand-written one hid at the package's index.
- **Breaking:** `@xynolog/react-ui` no longer exports `XynologResource`, an
  alias of `ResourceDescriptor`, nor re-exports `@xynolog/core`'s
  `Annotation`. A caller takes `ResourceDescriptor` and imports `Annotation`
  from `@xynolog/core`.
- The SDK takes protocol#154 and protocol#155, with no change in what it
  writes or how a signal fails. A number a payload carries without naming
  it was already read as a double and written as Number::toString writes
  it, and a test now holds every case of `json/number-cases.json` so; a
  signal whose payload holds a NaN already throws in the caller's call.
- **Breaking:** `initObservabilityNode` (`@xynolog/observability/node`)
  records the spans the sampler `OTEL_TRACES_SAMPLER` names, with
  `OTEL_TRACES_SAMPLER_ARG` for a ratio, as every Xynolog SDK does:
  `always_on`, `always_off`, `traceidratio` and their `parentbased_` forms,
  and `parentbased_always_on` when it is unset. `@opentelemetry/sdk-trace`'s
  `TracerProvider` does not read the variable, so it recorded every span
  whatever the variable named. A value naming no such sampler, or a ratio
  outside 0 to 1, is refused with an error.
- **Breaking:** the SDK takes protocol#151, under which a conformance case's
  `telemetry` is `recorded` or `dropped`, where it was `true`, and a
  conformance driver's `frame` line carries the trace the frame was delivered
  in. The generated type of a case's `telemetry` holds the two, and that of
  the frame line gains `trace`. The wire driver writes that trace.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. `@xynolog/core` no longer exports `BUS_OPS` or
  `BusOp`: `SERVICE_TELEMETRY_LOG_LINES.bus.ops` and
  `ServiceTelemetryLogLinesBusOpsItem` are them. `PayloadBusOp` is every one
  of the enum's ops but `LINGER`.
- In Node, the bus log (`XYNOLOG_BUS_LOG`) writes to stderr with
  `console.error`, where it wrote to stdout with `console.debug`, as every
  Xynolog SDK now does: a program's stdout is its own. A browser's console
  still has it at the debug level.
- **Breaking:** a bus log line shows the trace what it says travels in, as
  Protocol's `service-telemetry/log-lines.json` states: an emit's, an
  upload's and a read's, the trace the traceparent it is sent with names; a
  frame's, the trace it is delivered in. `busLog` takes that trace (a
  `TraceCarrier`) as its last argument, where it asked a provider for the
  active span's. A frame's line no longer shows the `_trace` its payload
  carried.
- **Breaking:** a `FrameSink` takes a frame whole, `emitFrame(channel,
frame)`, where it took `emit(channel, payload, envelope)`, and
  `relayFrames` hands it each frame as it was delivered, its trace included,
  with no scope. An `ITransport` is no longer a `FrameSink`: a relay sinks
  into an `EventBus`, or into a sink of its caller's making.
- The SDK takes protocol#149. The HTTP transport delivers a frame sent under
  no trace, on any channel, in the trace of the `bus.recv:{channel}` span it
  was received in when the installed tracer records that span, written as
  W3C trace context (EVENT-BUS.md, Trace context on a relayed frame): the
  frame's `trace`, and a `Delivered`'s. It was delivered in none. With no
  tracer installed, or a sampler that drops the span, it is delivered in
  none, as before. A held job whose reply is delivered so continues that
  trace, as it did.
- **Breaking:** a trace is read and written as W3C trace context whatever
  OpenTelemetry propagator the process installed, or none (EVENT-BUS.md,
  Trace context on a relayed frame). `withTraceparent` reads its carrier, and
  `getActiveTraceparent` writes the active span, with W3C's trace-context
  propagator, where both went through the installed one. So under no
  propagator, or one that reads and writes no W3C trace context (B3 alone,
  baggage alone), an emit and every content request carry the active span
  in `traceparent` and `tracestate`, and a frame that carried a trace is
  received in a `bus.recv:{channel}` span that is its child, which its held
  job continues. In v0.8.1 they carried no trace there, and the recv span
  was no child of the trace the frame carried. A process that installs W3C's
  propagator sees no change.
- **Breaking:** `setBusLogTraceIdProvider` is `setActiveTraceProvider`, and
  its provider answers the active trace as a W3C `TraceCarrier`, where it
  answered a trace-id. `@xynolog/observability` registers
  `getActiveTraceparent`, its one W3C writer, when it loads.
  `FaultyTransport` relays a frame
  emitted on it, a request's echo among them, in that trace, the one it was
  sent under, through `emitFrame`, as the Python, Rust and Kotlin testing
  kits and a gateway do; it relayed it in none. With no provider registered
  there is no trace.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `ConformanceStepBackendTurnedAway` is
  `'refused'` or the object, where it was a `string` or the object.
- **Breaking:** `BUS_OPS` and `BusOp` take in `LINGER`, as
  `service-telemetry/log-lines.json`'s `ops` states them, and are generated
  from it (`bus-log-line.ts`). `busLog` takes a `PayloadBusOp`, every op but
  `LINGER`, whose line `busLogLinger` writes: a `BusOp` is no longer one
  `busLog` takes.
- The bus log writes a line's parts from the table's `parts`, in their order,
  each cut to the table's `characters`, valued by the generated `BusPart`,
  where it spelled ` scope=`, ` cid=` and ` trace=` by hand. `busLogTagOf`
  reads a line back by a pattern built from the table's head and parts.
  Every line is as it was.
- The marks the corpus test of payloads reads are each case step's
  `turnedAway`, as Protocol states it (`"refused"`, or `readWithout` the
  members a reader leaves out), where the test kept a table of its own.
- The conformance worker driver takes a timing override whose name is a
  `ClaimOptions` member to the worker, and leaves the client's timing as
  the table's. A test holds its split to every timing override the worker
  suite's cases state, read from the case files, and to refusing a row only
  the client reads.
- A total, an offset, a limit and a count of tokens are each a whole number
  within the bounds Protocol states (protocol#144): a value read refuses one
  with a fractional part, a `limit` or a count of tokens below 1, and any
  below 0, as malformed. Their types are `number`, as they were.

- **Breaking:** each schema that holds a text, a number, a list or a map is
  a type of its own, as the Go, Rust, Kotlin, Swift, Haskell and C# SDKs
  declare it, made by its one constructor in `@xynolog/core`, which bears
  the type's name, as theirs does, and checks nothing: `AccessToken`,
  `Binary`, `ContentFormat`, `CursorsPath`, `EnginesWithLimits`,
  `EphemeralEventId`, `HttpStatus`, `Image`, `KbDid`, `LastEventIds`,
  `PersistedEventId`, `ReplyEventId` and `RunInstance`, where
  `ContentFormat`, `CursorsPath`, `EphemeralEventId`, `PersistedEventId` and
  `ReplyEventId` were each its text. An access token is made by
  `AccessToken(value)`, which `@xynolog/sdk` exports too, where it was made
  by `accessToken(value)`. `kbDid(domain)` is the knowledge base's did, as
  it was. `StoredSession`'s `access` is an
  `AccessToken`, and `ResourceUpload`'s `file` a `Binary`, where each was a
  `string`. The service tables and `RETRY_RULES` hold each status as an
  `HttpStatus`.
- `XynologBrowser` follows what another context writes to its storage, as
  protocol#140 states it (`session/registry-cases.json`, `writtenElsewhere`):
  it holds the knowledge bases storage holds; when the active one is removed
  elsewhere it activates the first left, or none; when the active one's
  sign-in is deleted elsewhere its session ends and it stays active with
  none; and when a sign-in is stored elsewhere for the active one while it
  holds no session, it opens one. Another context's `activeKey`, and the
  sign-ins of knowledge bases not active, change nothing it holds. It
  followed only what is open and last viewed.
- **Breaking:** `XynologClient`'s namespaces are typed by the interfaces
  generated from Protocol's client surface (`client/surface.json`):
  `FrameNamespace`, `BrowseNamespace`, `MarkNamespace`, `BindNamespace`,
  `GatherNamespace`, `MatchNamespace`, `YieldNamespace`, `BeckonNamespace`,
  `JobNamespace`, `AuthNamespace` and `SystemNamespace`, each a member per
  method the surface states, taking its parameters and giving what its shape
  gives. The classes behind them are no longer exported. A test that built
  one takes a client's (`new XynologClient(transport, content, undefined,
{ timing }).browse`), and one that spied on a prototype
  (`BindNamespace.prototype.body`) spies on a client's own
  (`vi.spyOn(client.bind, 'body')`), as `@xynolog/sdk/testing` now says. What
  the surface states no method for is not on the client's namespaces:
  `browse`'s `attachPersistence`, `persistenceSettled`, `fetchesSettled`,
  `dispose`, `removeAnnotationDetail`, `updateAnnotationInPlace` and its
  `invalidate*` methods, `gather`'s `invalidateReferencedBy` and `dispose`,
  and `match`'s `invalidateResources` and `dispose`. A live query's
  `invalidate()` invalidates its key.
- `bind.body` takes the `BindBodyOperation`s its channel carries, which a
  `BodyOperation` is one of.
- `XynologBrowser.completeSignIn` reports an empty name believed as `''`,
  as the other SDKs do: `expected.name` is the label of the entry signed in to
  again, or the `expectedName` given, though it is empty, where an empty one
  was left out. `beginSignIn` keeps a `kbId`, `expectedDid` or
  `expectedName` that is `''`, where it dropped it.
- **Breaking:** the mark and yield state units' `failure$` is
  `Watched<DelegationFailure | null>`. `DelegationFailure`, now exported, is
  a `JobFailedError`, `JobCancelledError`, `GenerationStallError`,
  `BusRequestError` or `TransportError`, each carrying a
  `DelegationFailureCode`. An error a delegation ends with that is none of
  them is thrown, not wrapped in an `Error`.
- **Breaking:** `refuseUnscriptedOperation`, the testing kit's answer to a
  request nothing was scripted for, throws a `TransportError` with the code
  `error`, as the Python and Go testing kits refuse one.
- A test of `@xynolog/core` walks Protocol's conformance corpora
  (`sdk/wire`, `sdk/live` and `worker/cases`) with no gateway, as the
  Haskell, Kotlin, C#, Swift and OCaml tests do: every case is a
  `ConformanceCase`, and every payload a frame states is read as a client
  reads what its transport delivers (`asDeclared`) and written back as it
  was, a recorded event's as the schema of its payload. A failure whose code
  no client knows is read without its code. The corpus reaches it as data
  the generator writes, `cases/conformance_corpus`, and the schema of each
  recorded event's payload is a value, `PERSISTED_EVENT_PAYLOADS`, from which
  the persisted-event catalog's types derive.
- The SDK takes protocol#137. A held `ByteSource` states one length for
  the whole upload, the size its `Blob` has when the upload begins, which
  every progress report states; a file-backed `Blob` (Node's
  `fs.openAsBlob`) whose file changed before a sending fails that sending's
  read, so the upload fails with a `TransportError` coded `error` and is
  not sent again; no release sent a held file otherwise. A test now holds
  it. The wire driver takes `upload-held` and `resize-held`. `byteSourceOf`
  is the name Protocol's surface gives the bytes constructor, unchanged.
  `@xynolog/core` exports `System`, the system `stateDir` finds a state home
  on, which it took as `components['schemas']['System']`, and
  `@xynolog/sdk` exports `renewalDelayMs` beside `refreshDelayMs`, the names
  Protocol's surface gives TypeScript for both. One change is breaking:
  - **Breaking:** `XynologBrowser.signOut` and `removeKb` refuse an id the
    registry holds no knowledge base of and no sign-in is stored for, with
    `UnknownKbError` naming it, and change nothing it holds or keeps nor
    publish anything, where they accepted any id. A sign-in stored for an
    id with no entry, as another context's removal or a write cut short
    can leave one, is forgotten as any is: a sign-out revokes it, and a
    removal deletes it.
- The SDK takes protocol#136. `ByteSource`'s `Blob` is now generated from
  Protocol, which says every SDK takes an upload's bytes held by its host as
  well as produced, rather than written into the generator by hand. The type
  is unchanged.
- **Breaking:** `@xynolog/sdk/testing`'s `createTestClient` takes its
  `timing`, required, and `createTestSession` its `timing` and
  `transportTiming`, as a real client and session take the records their
  caller resolved. A test client waited `DEFAULT_CLIENT_TIMING` and a test
  session `DEFAULT_TRANSPORT_TIMING` whatever its test meant, the last
  testing kit of the nine to build a record of its own.
- **Breaking:** `@xynolog/react-ui/test-utils`' `renderWithProviders`,
  `createTestXynologWrapper` and `createTestBrowserWithSignals` take the
  `timing` and `transportTiming` of the browser they build, required, as
  `createTestSession` does (`TestTiming`). `renderWithProviders` given a
  `browser` takes none, since that browser waits its own. Each built its
  browser on `DEFAULT_CLIENT_TIMING` and `DEFAULT_TRANSPORT_TIMING` whatever
  its test meant.
- A service account's token (`ServiceToken`) is renewed by the schedule a
  session keeps: half its lifetime before it expires, at most
  `REFRESH_BEFORE_EXP_MS`. Its own `exp` and `iat` say how long it lives, or
  failing those the grant's `expires_in`, and it is never used past the
  expiry its grant states. It was renewed a fixed 30 s before expiry, a
  margin `client/timing.json` states nowhere, and a token whose grant stated
  no `expires_in` was never held, even when its claims said how long it lives.
- `refreshDelayMs` is `@xynolog/core`'s, beside `renewalDelayMs` (how long
  to wait before renewing a token of a lifetime) and `jwtPayload` (a JWT's
  payload). `@xynolog/sdk` still exports `refreshDelayMs`.
- `membersOf` holds the members of each part a schema is all of
  (`GenerationJobParams`'s `context` and `GenerationJobRequest`'s), where it
  held only the schema's own.
- react-ui's `@emits` and `@subscribes` documentation names each channel and
  no longer restates its payload in prose (`Payload: …`), which nothing held
  to `EventMap`; a test holds every such tag to a channel the bus has, and
  refuses one that restates its payload.
- A worker reads a claimed job's params as the schema the generated
  `JOB_PARAMS_SCHEMAS` names for its job type, from `JobCreateCommand`, where
  it held the names by hand.
- A test checks that a kept access token or HTTP status is held to its own
  schema: an empty token, or a status below 100, is an entry the cache never
  kept.
- The SDK takes protocol#134. `@xynolog/core` and `@xynolog/sdk` export
  `RequestFailureCode`, a bus or a transport code, which a failed request's
  error carries (`requestFailureCode(error)` reads it), and
  `DelegationFailureCode`, a job's code or its request's, which a delegated
  job's follower ends with. `RETRY_RULES` has the `follow` rule, and
  `RetryFacts` a `code`. `BrowsePanelOpenEvent` states `anchorRect`, which
  the SDK no longer adds to `panel:open`. Five changes are breaking:
  - **Breaking:** `XynologError` carries no `code`: it is made as
    `new XynologError(message, details?)`, and each error that carries a code
    declares it, typed by its vocabulary. `TransportError` is a transport's
    failure, with its `TransportErrorCode`: `APIError` and `UnansweredError`
    are one, and what was a `XynologError` coded `error` is one.
    `ITransport.errors$` is an `Observable<TransportError>`, and
    `XynologSession.errors$` says `XynologSessionError`s and
    `TransportError`s. `errorCodeOf(error)` reads the code of any SDK error
    that carries one.
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at the next poll only when the failure's code is one `follow` names
    (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`, `unavailable`).
    Any other ends `mark.delegate` and `yield.delegate` with that error,
    where every `XynologError` was asked again. The job is not cancelled.
  - **Breaking:** `XynologBrowser.setActiveKb` and `signIn` refuse an id the
    registry holds no knowledge base of with `UnknownKbError`, a
    `XynologError` that names it (`kbId`) and carries no code, and change
    nothing it holds or keeps, where `setActiveKb` kept the id as the active
    one and built no session, and `signIn` saved the sign-in first.
  - **Breaking:** `browse.files` resolves to `BrowseDirectoryResultResponse`.
    `BrowseFilesResponse`, which stated the same, is gone from Protocol and
    from `components['schemas']`.
  - **Breaking:** `yield.resource` and `IContentTransport.putBinary` take
    their bytes as a `ByteSource`, generated from Protocol's
    `client/types/ByteSource.json`: a `Blob` (a `File` among them), which the
    host holds and sends itself, or `{ open, length? }`, which the SDK opens
    afresh, a `ReadableStream<Uint8Array>` each time, for each sending of the
    upload. `byteSourceOf(bytes)` is one of bytes held whole, of their
    length. `ByteSource` and `PutBinaryRequest` are types of their own, no
    longer members of `records`. Over HTTP every opening is released however
    its sending ends. A browser page sends through `XMLHttpRequest` whether
    or not its caller asks for progress: a `Blob` as it is, and a source the
    SDK opens read into one for each sending. Anywhere else the body is
    streamed through the transport's `fetch`, never ky, with a
    `Content-Length` only where the source states its length. Progress counts
    the source's bytes, not the form's around them: `totalBytes` is the
    source's length, and absent where it states none, where it was the whole
    body's or 0, and `PutBinaryProgress` is `UploadProgress`'s `progress`
    phase; its last report is all of the source's bytes, and an empty source
    is reported once, as none sent. `inMemoryContent` reports its upload's
    bytes too. The span's `content.size_bytes` and the bus log's `sizeBytes`
    are left out where the source states no length. A source that cannot be
    opened, fails as it is read, or gives other than the length it states
    ends the upload with a `TransportError` coded `error`, whose `cause` is
    the source's own failure: it is not sent again, and is put on `errors$`.
    Releasing an opening that fails never changes the upload's outcome: an
    upload answered 2xx resolves with its resource, and a failed one fails as
    it failed; the release's failure is put on `errors$`, a `TransportError`
    coded `error` with it as its `cause`. `XynologError` and `TransportError`
    take an `ErrorOptions` last, for a `cause`.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. A worker's
  claims fail it at once with `job:fail`, as `'deterministic'`, with "the
  params of a `<jobType>` job are not `<schema>`'s: " and the first fault as
  its error.
  They send no `job:start`, hand the job to no one, and claim again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `annotationId` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** `CacheState`, `JobEvent`, `ResourceRepresentationStream` and
  `ByteStream` are generated from Protocol's `client/types` and exported by
  `@xynolog/core`, where `cache.ts`, `awaitable.ts` and `transport.ts`
  declared their own; `@xynolog/sdk` exports the same `CacheState` and
  `JobEvent`. Each branch is a type of its own: `CacheStatePending`,
  `CacheStateReady<V>` (which `isReady` narrows to), `CacheStateFailed`,
  and `JobEventCreated` through `JobEventComplete<C>`, the refused frame's
  data `JobEventRefusedData`. `JobEvent` takes its completion with no
  default: `JobEvent<JobCompletion>` where it was `JobEvent`.
  `ResourceRepresentationStream`'s `stream` is a `ByteStream`, a
  `ReadableStream<Uint8Array>`. `CacheStateFailed`'s `error` is an `Error`,
  as it was. Of the four, only `JobEvent`, the one that is JSON, is a member
  of `records`. Their census is gone.
- A key credential's grant holds its `grant_type` to the generated
  `ClientSecretForm`'s, as the secret's form does, where nothing checked the
  value it wrote by hand.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  and exported by `@xynolog/core`; `@xynolog/sdk`'s state units export the
  same type. Its own census is gone.
- The cases the tests read are the pinned Protocol's: `JobEvent` states its
  completion's type parameter, `C`; `CacheState` marks its failure as the
  SDK's own error; and the client surface names the members of a discovery's
  read `DiscoveryAbsent`, `DiscoveryManaged` and `DiscoveryUnchanged`. What
  the SDK exports is unchanged.
- `Bus.request` takes its operation's request payload, typed by the operation,
  and resolves to the whole payload of its result channel, as Protocol's wire
  states `request`, where it resolved to that payload's `response`.
  `BusResult<Op>` types what it resolves to; `BusReply` is gone. A caller
  reads `.response` itself.
- **Breaking:** `BusEnvelope` is gone. What `emit` and a transport take
  beside a payload is Protocol's `Envelope` record, which `@xynolog/core`
  exports by its name, where `BusEnvelope` named the bus frame's envelope
  members.
- **Breaking:** `Delivered` is generated from Protocol's
  `client/types/Delivered.json` and exported by `@xynolog/core`, where
  `bus.ts` declared an interface of its own. It carries no `status`, and
  neither does `Refused`: a reader tells a refusal from a frame with
  `instanceof Refused`, as `EventBus.on`'s readers do. Its own census is gone.
- `@xynolog/react-ui`'s gather step starts at the depth, the number of
  resources and the content choice `gather.resource` takes when they are
  left out, and the reference wizard searches with `match.search`'s limit.
  It still asks for a summary, which `gather.resource` leaves out unless
  asked.
- The sign-in store holds each entry to the Required table's `SignIn`
  (`faultOf('SignIn', …)`), as every SDK does: an entry with a fault as
  Protocol's `SignIn` states it, such as an empty access token (an
  `AccessToken` is at least one character), is no sign-in.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec.providers` is a
  `Partial<Record<InferenceProvider, Provider>>`, and
  `ServiceTelemetryTelemetry.sdk` is keyed by
  `ServiceTelemetryTelemetrySpansItemServicesItem`.
- Each `DiscoveryAbsentReason` value says what it means, as
  `client/discovery-absent.json` says it.
- A frame's refusal is `FrameRefusal`, the type of Protocol's
  `client/types/FrameRefusal.json`, where `@xynolog/core` declared a
  `FrameRefusal` class of its own. A transport and a typed read deliver it,
  in place of a frame, as a `Refused`, which holds it as `refusal`: a reader
  tells one apart with `instanceof Refused`, and reads
  `refused.refusal.member` where it read `refusal.member`. Its `channel` is a
  `string`, as Protocol states it, where it was a `keyof EventMap`. A refusal
  is made as `new Refused({ channel, member, reason, payload })`. A refusal
  of a frame delivered on a resource's scope carries that `scope`, as every
  SDK's does, and `asDeclared` takes the frame's envelope where it took its
  correlation id.
- A value's first fault is `Fault`, the type of Protocol's
  `client/types/Fault.json`, where `@xynolog/core` declared an interface of
  its own.
- What `browse.files`, `gather.resource`, `match.search`,
  `XynologSession.fromKept` and `createTestSession` take for an option left
  out is generated from Protocol's `client/option-defaults.json`. The values
  are as they were.
- A schema a `$ref` names at a place within a file is one type, named where
  that place is stated, wherever it is referred to: the Archivist layout's
  trees are all `ArchivistLayoutEventStreamTree`, every error vocabulary
  whose codes state only their docs is `ErrorsCodesJob`, the SDK's telemetry
  instruments are `ServiceTelemetryTelemetryMetricsItemInstrument`, and the
  rest. The type each reference was given of its own
  (`ArchivistLayoutViewTree`, `ErrorsCodesSession`, …) is gone.
- `PutBinaryRequest` is `records['PutBinaryRequest']`, generated from
  Protocol's `client/types/PutBinaryRequest.json`, and its `file` is a
  `Blob`, where it was a `File | Buffer`: a browser's `File` is one, and a
  Node `Buffer` is uploaded as `new Blob([new Uint8Array(buffer)])`. A `File`
  is sent as it is; other bytes are sent as a file named for the resource,
  of its format, as a `Buffer` was.
- `ResourceRepresentation` is `records['ResourceRepresentation']`, generated
  from Protocol's `client/types/ResourceRepresentation.json`, and its `data`
  is a `Blob`, where it was an `ArrayBuffer`: `browse.resourceRepresentation`
  and `getBinary` answer the bytes as the response held them. A reader that
  wants them as a buffer has `await data.arrayBuffer()`.
- `EngineWithLimits` is `records['EngineWithLimits']`, generated from
  Protocol's `client/types/EngineWithLimits.json`, with the members it had,
  and `EnginesWithLimits` is its list; `browse.engines()` is a
  `CacheObservable<EnginesWithLimits>`.
- A retry budget is `RetryBudget`, the type of Protocol's
  `client/RetryBudget.json` (`components['schemas']['RetryBudget']`), where
  it was `RetryPolicy`: `EMIT_RETRY` and `REFRESH_RETRY` are one, and
  `retryWithBackoff` and a transport's `emitRetry` take one. Its members are
  as they were.
- `ResourceUpload`'s `file` is `components['schemas']['Binary']`, the type of
  Protocol's bytes held whole, which is a `Blob`, where `file` was a
  `string`. A browser's `File` is one as it is.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- So is one in the emit reply, and in the open resources and last-viewed a
  browser keeps. A reply that does not read is no count, and a stored entry
  that does not read is none. A write from another context that does not
  read leaves the current state as it was.
- `GetAnnotationsResponse`'s `motivation` is an optional `Motivation`, where
  it was `Motivation | null`. Protocol no longer allows it to be null: a null
  for it is refused as malformed.
- The element of an answer format (`WorkerAnswerFormatsFormatsItem`'s
  `element`) carries Protocol's description of it.
- A knowledge base's DID in a health reply is a `KbDid`, and a follower's
  progress a `FollowerFollowing`, where each was a plain string or an object
  stated in place.
- `OpenResource` is `@xynolog/core`'s, the type Protocol states, which
  `@xynolog/sdk` exports as it did its own.
- The sdk's names for Protocol's types are Protocol's: `ResourceList` is
  `ListResourcesResponse`, `ResourceListFilters` `BrowseResourcesRequest`,
  `MatchedResources` `MatchResourcesResponse`, `MatchSearchProgress`
  `MatchSearchResult`, `CreateAnnotationInput` `CreateAnnotationRequest`,
  and `CreateResourceInput` `PutBinaryRequest`. `mark.annotation` answers
  `MarkCreateOkResponse`.
- `job.pollUntilComplete(jobId, options?, onStatus?)` takes `JobPollOptions`
  (`everyMs`, `withinMs`) and its callback apart, as `client/surface.json`
  states it; it took `{ interval, timeout, onProgress }`.
- `gather.resource` takes `GatherResourceOptions` and `match.search`
  `MatchSearchOptions`.
- `yield.resource` hands its `PutBinaryRequest` on whole, so a clone's
  `cloneToken` and `archiveOriginal` reach the upload. `PutBinaryRequest`'s
  members are the schemas': `format` is text, and `sourceAnnotationId`,
  `sourceResourceId` and `jobId` are their kinds of id, no longer any text.
- `AnchorRect` is Protocol's, and `browse:click` carries it as
  `BrowseClickEvent` states it.
- `RETRY_RULES` retries what `retry/rules.json` states, read from the
  table, where each rule listed its statuses by hand.
- A discovery document is read by its schema; a refused one says the first
  fault the schema finds.
- A sign-in pending its redirect is read as `PendingAuthorization`, the record
  Protocol states, which `@xynolog/sdk` exports from `@xynolog/core`; a
  stored one its schema refuses is no sign-in pending. Where each stream was
  is written as `LastEventIds`.
- A stream's place is what `isPlace(scope, id)`, which `@xynolog/core`
  exports, says `LastEventIds` holds: the transport's place in each scope and
  the places kept are decided by it.
- Every type of its own that a schema states in place (an object of members,
  a union, an `allOf`, an enumeration of several values) is a type
  `@xynolog/core` exports, by the name every SDK gives it
  (`KnowledgeGraphNodesItem`), and the member that holds it is of that type.
  It was written in place, reached only through its member
  (`components['schemas']['KnowledgeGraph']['nodes'][number]`). A property of
  one value is still that literal. `@xynolog/core` exports every type
  `types.ts` declares, so `records` and `tables` too, beside `components`.
- `LastEventIds` is keyed by `ResourceId`, as its schema's `propertyNames`
  states, where any text was a key: a map whose members' names Protocol
  holds to a kind of id is a `Record` of that kind.
- A held job's `trace` is a `TraceCarrier`, never `undefined` (WORKER-CONTRACT
  T1): a job whose reply arrived in no trace states the one begun for it, in a
  process that has set up no OpenTelemetry too.
- The claims fail loudly, naming the job, when the reply a claim resolved
  with was never seen to arrive, where they ran the job in a trace begun for
  it. The arrivals read every `job:claimed` before the claim's request
  resolves, so this is a broken invariant.
- The tests that read Protocol's case values (`$var`, `$join`, `let`, the
  names the suite binds) read them through one module, core's
  `__tests__/case-values.ts`: the corpus test of payloads, and
  `@xynolog/sdk`'s tests of a held job, which read the worker cases from the
  generated corpus. `@xynolog/sdk`'s typecheck takes in what lies outside the
  package (`rootDir` `..`), and its build still emits from `src`.
- A held job holds `HeldJobRecord`, the record Protocol states for the job
  its claim hands it, as `record`, which `@xynolog/core` and `@xynolog/sdk`
  export. Its `jobId`, `resourceId`, `params`, `completedUnits`,
  `unitCursors`, `retryCount` and `maxRetries` are the record's members, of
  the record's types: `completedUnits` is a `string[]` and `unitCursors` a
  `{ [key: string]: UnitCursor }`, where each was its read-only array or
  `Record`.
- The placement of a knowledge base is `KbPlacement`, where it was
  `DiscoveredKBPlacement`, `KnowledgeBaseStatusPlacement`, `RootPlacement`
  and `TargetKind`, one type each place it was stated; an inference provider
  is `InferenceProvider`, where it was `EngineProvider`.
- A default the service owns is no longer sent when the caller leaves it
  out, and the service's own applies (protocol#109): `browse.resources` and
  `match.resources` no longer send `limit: 100` and `offset: 0`,
  `gather.annotation` no longer sends `contextWindow: 2000` (nor `options`
  when none are given), and `match.search` no longer sends
  `useSemanticScoring: true`. A stated value is sent as stated.
- `DISCOVERY_URL_PATH` is generated from `client/surface.json`.
- `@xynolog/sdk` no longer exports `System`: `stateDir` takes Protocol's
  `components['schemas']['System']`.
- Discovery's types are the ones Protocol states, which `@xynolog/core` and
  `@xynolog/sdk` export: `DiscoveryState`, `DiscoveryRead` (in place of
  `DiscoveryReadResult`) and `DiscoveryDiff`, with their members
  `DiscoveryAbsent`, `DiscoveryManaged` and `DiscoveryUnchanged`. A
  `DiscoveryDiff` names in `duplicated` each address more than one of its
  state's knowledge bases is at.
- `UploadProgress`'s `started` and `progress` reports state `totalBytes`
  only when the upload's source states its length (protocol#121), so it is
  optional. Every upload holds its bytes whole and still reports it.
  `UploadProgressBar` shows a `progress` report with no `totalBytes` as it
  shows one whose total is unknown.
- `XynologClient`'s options `busTimeoutMs`, `invalidationWindowMs`,
  `jobSilenceMs` and `jobStatusPollMs` are one, `timing`, a
  `ClientTiming`; `busTimeoutMs` is its `busRequestTimeoutMs`.
  `BrowseNamespace`, `GatherNamespace` and `MatchNamespace` take it as the
  `timing` of their options, in place of `busTimeoutMs` and
  `invalidationWindowMs`, and `MarkNamespace` and `YieldNamespace` take it as
  their last argument. `createTestClient` and `createTestSession` take
  `timing` in place of `busTimeoutMs`.
- `HttpTransport`'s config members `timeout`, `reconnectMs`,
  `streamOpenTimeoutMs`, `lazyRemoveMs`, `lingerMs`, `emitRetry` and
  `seenEventIdsCount` are one, `timing`, a `TransportTiming`;
  `timeout` is its `httpRequestTimeoutMs`.
- `createHoverDwell`'s delay may be left out, and is then `HOVER_DELAY_MS`.
- The client assertion's type and lifetime, which a key credential's
  assertion carries, are generated from Protocol's
  `session/client-assertion-cases.json`. Their values are unchanged.
- **Breaking:** every request waits the timing its caller gives. The
  constants of the eleven timing rows a caller may set,
  `BUS_REQUEST_TIMEOUT_MS`, `INVALIDATION_WINDOW_MS`, `JOB_SILENCE_MS`,
  `JOB_STATUS_POLL_MS`, `EMIT_RETRY`, `HTTP_REQUEST_TIMEOUT_MS`,
  `STREAM_OPEN_TIMEOUT_MS`, `RECONNECT_MS`, `LINGER_MS`,
  `SEEN_EVENT_IDS_COUNT` and `LAZY_REMOVE_MS`, are gone: each value is the
  member of its name in `DEFAULT_CLIENT_TIMING` or `DEFAULT_TRANSPORT_TIMING`,
  and nowhere else. The SDK reads neither record; a caller builds its own
  from them (`{ ...DEFAULT_TRANSPORT_TIMING, httpRequestTimeoutMs: 5_000 }`),
  and a census holds the library source to that.
  - Every maker of a request takes the record it waits, whole and required,
    where it took a `Partial` the SDK filled in, or nothing:
    `new XynologClient(transport, content, gateway, { timing })`;
    `HttpTransportConfig.timing`; `new Bus(transport, clientTiming)`;
    `new ServiceToken(credential, transportTiming, fetch?)`;
    `currentUserOf(baseUrl, token, timing, fetch?)`; `agentToken`'s and
    `startAgentSession`'s `timing`; `discoverIssuer(target, timing, fetch?)`,
    `beginAuthorization(opts, pending, timing, fetch?)`,
    `completeAuthorization(callbackUrl, pending, timing, fetch?)`,
    `refreshAtIssuer(endpoint, clientId, refresh, timing, fetch?)`,
    `revokeAtIssuer(endpoint, clientId, refresh, timing, fetch?)`,
    `renewKept(kept, holding, timing, fetch?)` and `signInWithDeviceGrant`'s
    `timing`; `signOut(kept, timing, fetch?)`;
    `httpDiscovery(timing, url?, fetch?)`;
    `describeConnection(target, access, clientTiming, transportTiming, fetch?)`;
    `XynologSession.signInDevice`'s `transportTiming`; and `clientTiming` and
    `transportTiming` of `XynologClient.fromHttp`, `XynologSession.fromHttp`
    and `fromKept`, `XynologBrowser`, `getBrowser` and
    `createHttpSessionFactory({ clientTiming, transportTiming, fetch? })`,
    which took its `fetch` first. A `XynologSession`'s config carries its
    `transportTiming`.
  - A caller's record now reaches every request Protocol says it bounds.
    These waited the table whatever the caller gave: each request to an
    issuer (its discovery, the authorization code's and the device's grants,
    refresh and revocation); a `ServiceToken`'s discovery and grant; who a
    token is, asked by an agent's sign-in and by a session over a kept
    sign-in; the launcher's discovery read; the connection a completed
    sign-in describes; `mark`, `bind`, `frame`, `yield` and `job` over the
    bus, the delegations and their job-status poll, `gather.annotation`,
    `gather.resource`, `match.search` and `client.wire`'s requests;
    `job.pollUntilComplete`'s wait for each status; and a session's backoff
    after a renewal that got no answer, which starts at the transport's
    `reconnectMs`.
  - The client makes one `Bus` over its transport with its `ClientTiming`,
    `client.wire`, and hands it to every namespace; no namespace makes its
    own. `wire.request`'s deadline may be left out, and is then the client's
    `busRequestTimeoutMs`. `FrameNamespace`, `BindNamespace` and
    `BeckonNamespace` take the wire where they took the transport;
    `MarkNamespace(wire, bus, timing)`, `YieldNamespace(wire, bus, content,
timing)`, `BrowseNamespace(transport, wire, bus, content, { timing,
cachePersistence? })`, `GatherNamespace`, `MatchNamespace` and
    `JobNamespace(transport, wire, bus, timing)` take it with the client's
    whole record; `ClaimsObservable(bus, wire, options)` takes the job
    namespace's wire.
  - `@xynolog/react-ui`'s `XynologProvider` takes `clientTiming` and
    `transportTiming` (`XynologProviderBuilds`) unless it is given a
    `browser`, and `useKBDiscovery(options)` reads with the `transport` or
    the `timing` its options give.
  - `@xynolog/sdk/testing`'s `createTestClient` takes its `timing` whole,
    where it took what differed from the table; left out, it is
    `DEFAULT_CLIENT_TIMING`. `createTestSession` builds its session over
    `DEFAULT_TRANSPORT_TIMING`.
- The tests of a held job's stall read the stall check's clock as the test
  moves it, not the machine's. On a loaded machine 15 ms between a job's
  progress reports could outlast the 40 ms threshold, and a job that kept
  reporting was reported stalled.
- A test counts at a gateway on a real socket what `currentUserOf`, a
  session's ask of who its token is, and a read of the transport send when
  the connection the runtime's `fetch` kept is closed with no answer, and
  again on the next: each reaches the gateway twice, so the SDK's one resend
  is the only one and the `fetch` sends none beneath it
  (`TRANSPORT-CONTRACT.md` § Failures).
- The claims tests of a commit's wait and of a vital's age, the actor-state
  tests, and the XHR transport's timed tests move vitest's fake clock rather
  than wait on the machine's: each wait ends at the instant it is due, so a
  loaded machine cannot outlast it. The test of an upload cancelled while its
  connection is stalled waits on the gateway's stall, not on its source going
  quiet, and holds no bound on what the source gave: how much the HTTP stack
  takes before it blocks is the host's.
- **Breaking:** a NaN or an infinity, which JSON has no text for and RFC 8785
  refuses to write, is refused wherever the SDK sends or keeps JSON, where
  `JSON.stringify` wrote `null` in its place. `@xynolog/core` exports
  `refuseNonFinite`, the replacer each such write is made with; it throws a
  `TypeError`, as `JSON.stringify` refuses any value that does not encode. An
  emit, a bus request and a subscription's body, an upload's `entityTypes`
  and `generator`, a client assertion's segments, the canonical form an
  annotation's id is hashed from, a kept query's document and the stream's
  places, a stored session, the knowledge bases, a pending authorization, a
  browser's open and last-viewed resources, the sign-in store's file, and
  `@xynolog/react-ui`'s `useLocalStorage` are written with it. An emit whose
  payload holds one rejects with that `TypeError` before its line is written
  or anything is sent; a kept query's save is refused as a save the storage
  refuses. A signal of the viewer's own on its local bus (`browse.click` and
  `openResource`, `match.requestSearch`, `mark.request`, `submit` and
  `reportDeleteError`, `beckon.hover` and `sparkle`, `bind.initiate` and
  `reportBodyError`, `yield.clone`) writes its payload with it before it is
  emitted: one that holds a NaN or an infinity throws that `TypeError` in the
  signal's own call, and no subscriber receives it. `requestSearch` refused
  one only later, as a `match:search-failed` frame.
- **Breaking:** the sign-in store (`tokens.json`) is written in the one
  layout every SDK writes it in, the text Protocol states (protocol#160):
  each object's members sorted by key, by UTF-16 code unit as RFC 8785 sorts
  them, at every depth, those it does not understand among them; two spaces
  of indentation a level, each member and item on a line of its own; each
  number by the rule; one newline at the end. It wrote each object's members
  in the order `JSON.stringify` enumerates them. The store's tests run
  Protocol's `layout` table: the text written for each document, and each
  file the store never writes over.
- **Breaking:** a read of the sign-in store (`tokens.json`) that holds,
  anywhere, a number no double holds (`1e400`) fails, as a read of a file
  that is not a JSON object does (protocol#168): an entry's `held`, `keep`,
  `renewed` and `forget` each throw. `JSON.parse` read it as an infinity, so
  a read gave the sign-in, and only a change was refused, at its write. The
  store's tests read each file of Protocol's `layout` table that is no
  document, and that read fails.

### Removed

- The `[bus DROP]` warning, which no other SDK writes and Protocol's bus
  log does not name. In Node it warned when a reply carrying a correlation
  id was emitted with no observer on a channel no transport bridges. Every
  reply the registry declares is bridged, so only a channel made by hand
  could set it off, and its advice was to edit generated files.
- **Breaking:** `@xynolog/observability/node` reads no `OTEL_*` variable
  itself, as no other Xynolog SDK does; they are OpenTelemetry's SDK's to
  read. `initObservabilityNode` installs spans and metrics exported over
  OTLP/HTTP whenever it is called, and the exporters read where to from the
  standard `OTEL_EXPORTER_OTLP_*` variables: a process with nowhere to export
  to does not call it. Gone: its reading of `OTEL_SDK_DISABLED`,
  `OTEL_SERVICE_NAME`, `OTEL_TRACES_SAMPLER` and `OTEL_TRACES_SAMPLER_ARG`
  (the sampler is `sdk-trace`'s default, parent-based and always on),
  `OTEL_METRIC_EXPORT_INTERVAL` (metrics export at `sdk-metrics`' default
  interval) and `OTEL_METRICS_EXPORTER`, the console exporters
  `OTEL_CONSOLE_EXPORTER` chose, which is no standard variable, and
  `metricsExporterKind`. A program that wants them all read sets up
  `@opentelemetry/sdk-node` itself.
- **Breaking:** `initObservabilityNode` installs no propagator, where it
  installed W3C's trace-context propagator for the whole process. The SDK
  reads and writes a trace as W3C trace context itself, whatever propagator
  is installed, or none. A program whose own code or other instrumentation
  calls `propagation.inject` or `propagation.extract` installs the propagator
  it wants, such as `propagation.setGlobalPropagator(new
W3CTraceContextPropagator())`.

- **Breaking:** the namespaces' last aliases, for the generated types they
  named: `GatherAnnotationComplete`, `ReferencedByEntry`
  (`GetReferencedByResponseReferencedByItem`), `AnnotationHistoryResponse`
  (`GetAnnotationHistoryResponse`) and `User` (`UserResponse`), each
  `components['schemas'][…]` of `@xynolog/core`.
- **Breaking:** `ClientSecretForm` from `gateway-http`: it restated the
  generated `components['schemas']['ClientSecretForm']`, which a service
  account's form is now held to.
- `isSignIn`, which held a value only to the members `SignIn` requires: the
  store holds an entry to the Required table's `SignIn`.
- `STARTUP_FETCH_RETRY`. An agent's sign-in (`agentToken`, and so
  `startAgentSession`) is made once, as every SDK makes it: a failure is
  thrown as it came, and starting the sign-in again is the service's, on its
  own backoff (Protocol's WORKER-SERVICE R3). `agentToken` takes no
  `onRetry`.
- `retryWithBackoff`'s `onRetry`, and `RetryAttemptInfo`, which nothing
  else used. Its `signal` is its fourth argument.
- `IssuerEndpoints`, for `PendingAuthorization['issuer']`.
- `Brand`, and `EventSignature` with `StoredEvent`'s `signature`, which
  nothing wrote or read.
- `createCache`'s `saveDebounceMs`: a cache saves `SAVE_DEBOUNCE_MS` after
  its values change.
- `ResourceGatherOptions`, for `@xynolog/core`'s generated
  `GatherResourceOptions`. A gather state unit's `gatherAnnotation` takes
  the generated `GatherAnnotationOptions`.

### Fixed

- Protocol 716b8d1 (protocol#170): `parseJwtExpiry` gives null for a token
  whose `exp` is past the greatest double (`1e400`), where it gave an invalid
  `Date`, and reads `exp` as `refreshDelayMs` does, by `secondsClaim`, which
  `@xynolog/core` now exports.
- `FaultyTransport` (`@xynolog/core/testing`) marks each frame its stream
  carries as `HttpTransport` marks a frame it reads: in its
  `bus.recv:{channel}` span, in the trace it was sent under, and delivers it
  in the trace that gives. A reply, sent under none, is in the trace its
  arrival began when the installed tracer records it, so a job held over the
  double is in that trace, and a parent-based sampler records what is done
  for it. It was delivered in no trace, and the job held in an unsampled one
  of its own. The marking is `@xynolog/observability`'s `receivedFrame`,
  which `HttpTransport` now receives every frame through too, and which
  `@xynolog/core` reaches through the new `setArrivalMarker`, registered when
  `@xynolog/observability` loads, as `setActiveTraceProvider` is.
- A frame a transport bridges onto a client's own bus (`client.bus`) is in
  the trace the transport delivered it in, as the other SDKs' bridges keep
  it. It was published there with none.
- The `[bus DROP]` warning passes over a request: it carries the
  correlationId its reply will echo, and is no reply. A request
  `FaultyTransport` makes observable on its own bus, where no test reads it,
  was warned of as a dropped reply.
- A job a worker holds when its claims stop is failed in the job's own trace,
  the one its claim's reply arrived in (WORKER-CONTRACT T1), and so is one a
  claim is answered with after they stopped. The first was failed in the
  trace of whoever called `stop()`, and the second in none.
- A job whose claim's reply arrived in no trace has a trace begun for it
  (WORKER-CONTRACT T1): its messages are sent in that trace, and each such
  job in its own. They were sent in no trace, or in the caller's. The trace
  is that of the transport's `bus.recv:job:claimed` span for the reply,
  begun with no parent through the installed tracer, when its sampler
  records it, and a fresh unsampled one when it does not or no tracer is
  installed.
- A job whose claim's reply carried a trace is run in that trace in a
  process that has set up no OpenTelemetry propagation, read as W3C trace
  context (WORKER-CONTRACT T1). It was run in no trace there, or, once traces
  were begun for traceless replies, in a fresh one.
- The HTTP transport receives a frame sent under no trace in none: its
  `bus.recv:{channel}` span has no parent. It was a child of whatever span
  was active where the stream was opened or reopened, so a worker's
  traceless job could be run in the trace of what the worker's code was
  doing.
- A live annotations list keeps its `total`: one more for an annotation a
  patch adds at its end, the same for one it replaces where it is
  (`client/refresh.json`). A patch left the total as it was.
- A registry asks the issuer to revoke a removed knowledge base's refresh
  token, as it does on a sign-out (RFC 7009), in the background and as a best
  effort. A removal revoked nothing.
- `currentUserOf`, a session's ask of who its token is, is sent once more
  only when it got no answer. An answer of any status, a 503 among them, is
  not asked again (`session/cases.json`, `startup`); it was, once, for the
  statuses the `transport` retry rule tries again.
- `@xynolog/sdk/testing`'s `inMemoryContent` reads a source it opens as the
  HTTP transport reads one into a `Blob`, by `heldOf`: a source that cannot
  be opened, fails as it is read, or gives other than the length it states
  ends the upload with a `TransportError` coded `error`, whose `cause` is the
  source's own failure, and what it opened is released; a release that fails
  changes nothing of the upload. It held a source to no length, and failed
  with the source's failure as it came.
- `@xynolog/react-ui` components act on the props of their latest render:
  `CodeMirrorRenderer`'s `onChange`, each annotation panel's
  `onScrollCompleted`, the session and resource `SvgDrawingCanvas` and
  `AnnotateView` mark through, and the announcements
  `CollapsibleResourceNavigation` and `SettingsPanel` make. Each kept those
  of the render it was first made in.
- `HighlightPanel` submits a highlight once, when its pending annotation
  arrives, for the resource it shows then. It submitted the same highlight
  again whenever the session changed.
- `usePanelWidth` reads the saved width again when its `storageKey`,
  `minWidth` or `maxWidth` changes; it read it on mount alone.
- `assertStateUnitAxioms` in `@xynolog/core` gives the failure it reports as
  its error's `cause`, as the liveness axioms now do too.

## 0.8.1

### Changed

- Each package's npm page links to the repository's README and to its
  issues (`homepage`, `bugs`).
- `@xynolog/react-ui` no longer ships its components' TypeScript sources:
  of `src/components` and `src/features` it carries the CSS alone, which its
  stylesheets import.
- Each package's README reads as its npm page: what the package is, how to
  install it (`npm install`, taking releases up to the next minor), a first
  program, and, for `@xynolog/sdk`, connecting and signing in and the eight
  verbs. How to work on the packages moved to the repository's
  CONTRIBUTING.md.
- Each package's README links to the repository's files at the release's
  tag, so its links resolve on npm and show the files as of the release.
- Each package's coverage badge reads that package: `make test-typescript`
  measures every package's tests, `@xynolog/react-ui`'s in its four shards,
  and CI uploads the reports to Codecov.
