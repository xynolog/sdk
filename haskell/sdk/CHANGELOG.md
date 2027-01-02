# Changelog

The changes to the Xynolog SDK for Haskell, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Representation`, `representationChecksum` is a `Text`, where it was a
  `Maybe Text`.
- **Breaking:** `archivistLayout` states every kind of file there is in a
  knowledge base's folder, as `archivistLayoutFiles`: where it is, how it is
  written, the schema it keeps to, and who writes it (protocol#343). Its
  project file and the files that had a table of their own,
  `archivistLayoutChosenFiles`, are among them. A log's place is its
  `directory`, where it was its `path`, and `archivistLayoutStackDirectory` is
  where the stack's documents are. What the Archivist makes again from the
  record is a table of its own, `archivistDerived`.
- **Breaking:** of the functions of `Xynolog.ServiceTexts`,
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
  rules (protocol#351). `stewardRules` has `stewardRulesDefinitions`: each word
  that is defined, and each way for it to be so. `stewardWords` has
  `stewardWordsFacts`, the words that need code of their own, where it had
  `stewardWordsPredicates`. A part of a rule is a `StewardRulePart`, whose word
  is any there is.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `errorDataMayStillRun` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun.

## 0.8.5

### Added

- `ResourceOrigin`: the address a resource came from (`resourceOriginAddress`,
  an absolute URI) and how that address was learned (`resourceOriginLearned`,
  the new `OriginLearned`: `OriginLearnedGiven`, `OriginLearnedRead` or
  `OriginLearnedStated`). An upload states one as
  `putBinaryRequestOriginatedFrom`, and its form carries it as JSON text in the
  field `originatedFrom`, `resourceUploadMetadataOriginatedFrom`. One that
  states none sends no such field (Protocol c307272, protocol#267).
- The sdk conformance driver's `put` takes `originatedFrom`, an object, for
  Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `Job.create` asks for a job, a `JobDescription`, and answers with the job,
  which its caller need not follow. `Job.take` takes one that waits, and
  `Job.complete` and `Job.release` end the attempt of whoever holds it. Each is
  answered with whether it was accepted and the job as it stands, a
  `JobTakeReply` or a `JobReply`, so somebody who comes too late is told who has
  it, and nothing fails.
- `Job.workers`: the accounts whose programs take jobs, and what each of their
  workers accepts. `Browse.profiles`: everybody a knowledge base knows by name,
  or those of some DIDs, for whoever is to ask somebody by name (protocol#328).
- `Mark.delegate`, `Yield.delegate` and `Yield.delegateAnchoredText` take last
  whom the job is asked of, a `Maybe UserId`, `Nothing` for anybody
  (protocol#328).
- `Worker.Worker`: one of the things a program runs that take jobs, with the id
  it was made with, what it `accepts`, and its `engine` and `limits` where it has
  them (protocol#328). A program makes each once with `Worker.newWorker`, when it
  starts, and gives it to `Job.claim` of whatever client it has. So the job in
  hand, and an end that was not answered, outlive a client that is replaced. A
  client tells the queue which workers it runs before any of them claims, and
  again when that changes, and ends what a killed run of the program left.
- A held job is given back with `Worker.release`, with the units it reached: it
  waits for somebody again, and no try is spent (protocol#328).
- `Worker.accepted`: whether a held job is one of those its worker accepts.
- `Worker.setLimits`: states what an engine's service allows, once it is known
  or when it changes, and `Worker.withHeldJob` does the same with a held job of
  either verb.
- What was made for a job, by the record and by nobody's word: `jobCompleteMade`,
  and the same of a job that failed or was cancelled, a `JobMade`, which counts
  the annotations or names the resource or the text (protocol#328).
- `Xynolog.JobDescription`: what a job asks for, read from the job.
- A resource's scope carries the recorded cancellation of a job, the channel
  `job:cancelled`, whose event is a `JobCancelledPayload` (protocol#273), and
  that a job was given back, `job:released`, whose event is a
  `JobReleasedPayload` (protocol#328).
- `Xynolog.State.Jobs`: every job of a knowledge base, or of one of its
  resources, as one `JobsState` a program reads and watches: this client's own
  and everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each
  change as the dispatcher announces it.
- `Job.list`: one page of the jobs a knowledge base's queue has, or of one
  resource's, oldest first, the ended among them (protocol#274 and
  protocol#290). Its `JobListRequest` states a `jobListRequestLimit`, 1 to 200,
  and the place the page begins, `jobListRequestAfter`: the
  `jobListResponseNext` of the page before. A page with no
  `jobListResponseNext` is the last.
- `Job.announce`: every `job:announce`, a job as the queue has it after a
  change, or the id of one the queue has let go of (protocol#290).
- A job's metadata has a `jobMetadataRevision`, which each change of the job
  raises, and the params of a job of one annotation name it, as
  `jobParamsAnnotationId` (protocol#290).
- Who asked for a stop, and when: `jobRunningCancelRequested`, and the same of a
  job that ended after it was asked for, a `JobStopRequested` (protocol#273,
  protocol#276 and protocol#328).
- `specificResourceSelector`: the passage of its source a `SpecificResource`
  names, as a generation's citation states it (protocol#271).
- `Xynolog.ServiceTables.workerGenerationChoices`: the tasks and the structures
  a generation can be asked for, each with the label a client offers it by
  (protocol#272).
- A resource can hold several files (protocol#277). `Yield.representation` adds
  one to a resource, a `PutRepresentationRequest`, over the content transport's
  `putRepresentation`: its progress is an upload's, and awaited it gives the
  `AddRepresentationResponse`, the representation as the resource holds it.
- `putBinaryRequestRepresentations`: a new resource's further files, each a
  `PutRepresentationRequest`, sent with it in one upload. The upload's progress
  is one count of all its files' bytes, and its total the sum of their lengths,
  `Nothing` where one states none.
- `Browse.resourceRepresentation` and `Browse.resourceRepresentationStream`
  read the representation of a resource that has the checksum they are given.
  Given none, they read the display. The bus log's line of a read by checksum
  states the checksum.
- `application/vnd.apple.drawing` is a media type of the registry,
  `SupportedMediaTypeApplicationVndAppleDrawing`.
- The sdk conformance driver's `put` and `upload` take `representations`, for
  Protocol's `sdk/wire/content-upload-representations`.
- `serviceStatusContainer`, a `ServiceContainer`: the container a service runs
  in, by its name, the image it was started from, the most memory it may use and
  when it was started (protocol#281).
- `Xynolog.ServiceTexts` gains a function for each answer the Archivist gives a
  file added to a resource, such as
  `archivistMessagesHttpRepresentationPlaceTaken`, and for its refusal of new
  content sent to another place than the display's (protocol#277).
- `Instrument` (protocol#279): one thing an act was done with, such as a model,
  a text extractor, an application or a pen. It has an `instrumentName`, and may
  have an `instrumentProvider`, an `instrumentVersion` and `instrumentSettings`:
  numbers, texts, and true or false, each an `InstrumentSettingsValue`, under
  names of the writer's choosing. It is the caller's own word, which the
  knowledge base records beside who acted, and never checks. An `Annotation`, a
  `ResourceDescriptor` and a `Representation` have the instrument of the act
  that made them, such as `annotationInstrument`, and a `StoredEventResponse`
  its own, `storedEventResponseInstrument`.
- The calls that record something take a `Maybe [Instrument]`, last:
  `Frame.addEntityType`, `Frame.addEntityTypes`, `Frame.addTagSchema`,
  `Mark.annotation`, `Mark.delete`, `Mark.archive`, `Mark.unarchive`,
  `Mark.updateEntityTypes` and `Bind.body`, and a held job's `Worker.commit`,
  `Worker.complete` and `Worker.fail`. An upload states one as
  `putBinaryRequestInstrument`, each further file its own as
  `putRepresentationRequestInstrument`, and a clone as
  `createFromTokenOptionsInstrument`. Each call says its own, and none is kept
  for the next. A failure the SDK says of itself carries none.
- The sdk conformance driver's `put` and `upload` take an `instrument`, and so
  does each of their `representations`. The worker conformance driver's
  `commit`, `complete` and `fail` take one.
- `PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind of
  id of its own, which `mkPrincipalDid` makes.
- `ArchivistStreamName` (protocol#296): what a log of a knowledge base's record
  is called: `resources/` and a resource's id, `vocabulary`, or `principals/`
  and the DID of a person or an agent. The Archivist's routes gain those that
  read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `Xynolog.ServiceTexts` gains a function for the Archivist's refusal to start
  over an event file that is in no log, `archivistMessagesBootMisplacedEvents`,
  and those for what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `ConformanceStepBackendBackend` gains `ConformanceStepBackendBackendAdded`.
- `Xynolog.ServiceTexts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory` (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `Yield.message` uploads one as a turn, `Yield.turn` makes a
  resource the knowledge base has a turn, and `Mark.nameConversation` names the
  conversation. Their ids are kinds of their own, `ConversationId`, `TurnId`,
  `RunId` and `CallId`, and the caller makes them.
- `Client.conversation`, whose methods are `Xynolog.Conversation`'s: what is
  recorded of a model run over a conversation (protocol#303). `startRun` says
  what the model is given and shown, `callTools` each tool it calls, with its
  arguments, a `ToolArguments` of any JSON, `returnTool` what came of one, and
  `endRun` that the run ended with no answer. `Yield.givenText` keeps a text a
  model is given, its instructions or the definitions of its tools: the same
  text is one resource.
- `Browse.conversations`, `Browse.conversation` and `Browse.conversationRun`:
  live queries of the conversations a knowledge base has, of one, as a
  `Conversation`, and of one run over it, as a `ConversationRunDetail`
  (protocol#303). They are asked again when a turn is added, a conversation is
  named, and a run starts or ends.
- `resourceDescriptorMadeAs`, `scoredResourceMadeAs` and
  `resourceCreatedPayloadMadeAs` say that a resource was made as a message, as
  instructions or as the definitions of tools, a `MadeAs`, and
  `browseResourcesRequestMadeForConversation` admits those alone, or none of
  them (protocol#303).
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `Xynolog.Channels.channelFacts`: every channel's `ChannelFacts`, by its name.
  A channel's facts are what its payload is (`channelFactsShape`, a
  `ChannelShape`), the schema a payload emitted on it is validated against
  (`channelFactsValidate`), its kind, audience and effect, whether it never
  crosses the wire (`channelFactsInProcess`), who may emit it
  (`channelFactsMayEmit`), whether its emitter may say what they did it with
  (`channelFactsInstrument`), how it is delivered (`channelFactsDelivery`), and
  the stamps its payload's schema declares (`channelFactsStamps`). An event of
  the record's shape, a `ChannelShapeStoredEvent`, gives its `RecordStream`:
  what the stream it is in is of, and the member of the event that says which
  one. What is absent is `Nothing`.
- `MarkCommit`, `WeaveApplied` and `BusResumeGap` say what the bus registry says
  of them.
- `Yield.anchoredText`, and `Content.putAnchoredText`: the text of a file whose
  bytes are not its text, such as a PDF, with the place of each word, added as
  one of its resource's files (protocol#307). A `PutAnchoredTextRequest` says
  which bytes it was read from, as `putAnchoredTextRequestContentChecksum`, and,
  where those have a text already, which one it replaces. A `Representation` has
  a `representationContentChecksum`, which says of an anchored text what it was
  read from.
- `Yield.delegateAnchoredText`: asks for the text of a file to be read, and
  follows the job (protocol#308). The job's result, an `AnchoredTextJobDone`,
  says what became of the text.
- `Xynolog.Resources.unpackAnchoredText`: the text and the place of each word
  that such a file holds, or the decline that says why there is none.
- `Xynolog.Annotations.textUnder`: the text under a rectangle on a page, for the
  quote of an annotation drawn there. It refuses a text with an item outside it,
  as `annotationOfSpan` does.
- `Xynolog.Annotations.pdfFragment` and `pdfRectangle`: the `FragmentSelector`
  that holds a rectangle on a page of a PDF, and the rectangle one holds, or
  `Nothing` (protocol#329). A rectangle that no reader would find is refused with
  a `Left` that says why.
- `job:ask`, by which a service has the queue hold a job that a rule asks for,
  and `JobRule`, the rule: a job's metadata, its assignment and its end name it
  where nobody asked for the job (protocol#311). `Xynolog.ServiceTables` gains
  what the service that asks goes by: `stewardFollowed`, `stewardRules` and
  `stewardWords`.
- `Xynolog.ServiceTexts` gains a function for each refusal of an anchored text,
  such as `archivistMessagesHttpRepresentationTextReplaced`, and for what a
  worker says of a file it reads.
- `Xynolog.Timing.readerTimeoutMs`, how long what reads a file for a worker may
  take over one page, and `maxGeneratedBytesCount`, how large a file a worker
  makes may be (protocol#308).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods in `Xynolog.Control`, for
  the workers of a machine (protocol#295). `workersList`, `workersAdd`,
  `workersRemove`, `workersGive` and `workersWithdraw` are for the workers this
  machine runs: each is a `MachineWorker`, which can be added, removed, and
  switched on or off for one knowledge base. `identityWorkersList`,
  `identityWorkersGrant` and `identityWorkersRevoke` are for the workers that
  other people run and one knowledge base lets in, each an `IdentityWorker`.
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

- **Breaking:** a knowledge base's folder is called `.xyno`. `archivistLayout`
  names it, as `archivistLayoutFolder`, and says where its project file and its
  stack's documents are, as `archivistLayoutProjectFile` and
  `archivistLayoutStack`. `Xynolog.ServiceTexts.archivistLayoutStackInference`
  gives the place of an Inference document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `archivistLayoutStreamsResourcePath` and
  `archivistLayoutChosenFilesAnchoredTextPath` give the paths.
- **Breaking:** the module `Xynolog.ProtocolData` is gone from the package: only
  this repository's tests read Protocol's printed tree, through a loader of
  their own, which the source distribution leaves out. `Xynolog.Tables` still
  carries the tables the SDK keeps to.
- **Breaking:** the `rel` of a `Representation` says only what the file is for:
  `RepresentationRelDisplay`, `Source`, `Thumbnail`, `Preview`, `Optimized`,
  `AnchoredText` or `Other` (protocol#277). `original` and `derived` are gone.
  `Resources.getPrimaryRepresentation` returns the display, wherever in the list
  it is, and `Nothing` where there is none, where it returned the first of the
  list; `getPrimaryMediaType` reads the same one. This SDK reads no `original`
  that a service still sends, and an SDK of 0.8.4 or earlier refuses every
  resource whose display says `display`.
- **Breaking:** a stack document's `resourcesLimitsMemory` is a `MemoryLimit`,
  where it was a `Text`, and a `ServiceStatus` built whole states its
  `serviceStatusContainer`, after its `serviceStatusContainerState` in one built
  by position (protocol#281).
- The live queries that show a resource, `Browse.resource`, `Browse.resources`
  and `Match.resources`, ask again on `yield:representation-added` and
  `yield:representation-removed`: when a file is added to it or removed.
- **Breaking:** a `ContentTransport` has a `putRepresentation`, after its
  `putBinary`, and its `getBinary` and `getBinaryStream` take a `Maybe Text`
  after the resource, the checksum of the representation to read. So do
  `Browse.resourceRepresentation` and `Browse.resourceRepresentationStream`:
  `Nothing` reads what they read before.
- **Breaking:** a content transport's `putBinary` takes the `PutBinaryRequest`
  that `Yield.resource` is given, where it took a `ResourceUploadMetadata` and a
  `ByteSource`. The HTTP transport makes the form of it, so that what the form
  says of a resource's further files is said of the files it sends.
  `PutBinaryRequest` and `ResourceUpload` gain their further files, and
  `ResourceUploadMetadata` and `ResourceUpload` what is said of them.
- **Breaking:** Protocol c307272 (protocol#267):
  `resourceDescriptorOriginatedFrom` and `scoredResourceOriginatedFrom` hold a
  `ResourceOrigin`, where each held a `Text` that no released service wrote. A
  reader built on an SDK of 0.8.4 or earlier refuses a reply that holds one.
  `PutBinaryRequest`, `ResourceUploadMetadata`, `ResourceUpload`,
  `YieldCreateCommand` and `ResourceCreatedPayload` gain the member, so a record
  of any of them built whole states it.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `Job.status` gives a `Job`, where it gave a `JobStatusResponse`, which is
  gone. Match it for the state it is in, such as `JobJobComplete`, whose
  `JobComplete` holds the result. Its id, type, requester and creation time are
  in its `JobMetadata`, and its `JobParams` are there too. A dispatcher that
  answers the old shape is refused: a follower that asks one for a job's status
  ends with a `TransportError`, `error`.
- **Breaking:** a `YieldJobDone` states `yieldJobDoneCitations`, those made, and
  `yieldJobDoneCitationsDropped`, those the model wrote that were not
  (protocol#271). A worker that completes a `yield` job states both, and a
  completion without them is refused.
- **Breaking:** a record built whole states each member it gained, and one built
  by position shifts: `SpecificResource` its selector, before its purpose, and
  `JobCancelRequest` its `jobCancelRequestUserId`, first, which the gateway
  states and a caller leaves `Nothing`.
- **Breaking:** `Xynolog.Channels` exports a `JobCancelled`, the channel
  `job:cancelled`. A module that also imports `Xynolog.Types` or
  `Xynolog.ErrorCodes` unqualified says which `JobCancelled` it means.
- **Breaking:** `ChannelName`, `ScopedChannelName`, `UnscopedChannelName` and
  `OperationName` name the new channels, so a `case` that names every
  constructor of one names those too.
- **Breaking:** a delegation is a `Running Job JobComplete` and gives the job
  itself (protocol#328): each time the queue has changed it, as it was asked for
  first, and awaited, the `JobComplete`. It gave a `JobEvent` for each frame a
  worker sent. A job that waits again after a failure is given as that, with its
  `jobPendingLastAttempt`, and a job that failed or was cancelled is given before
  the follower fails with it. A follower gives up on no job by itself: whoever
  has it may be a person. So `Yield.delegate` takes no stall deadline.
- **Breaking:** `Job.claim` takes a `Worker`, and then a `Maybe ClaimOptions`,
  which holds waits alone. It took what the worker accepts (protocol#328).
  `Worker.newClaims` is gone: a worker claims through a client.
- **Breaking:** `Worker.next` takes an action, and hands it the held job or a
  `ClaimRefusal`, for as long as the action runs (protocol#328). An action that
  returns or throws with no end said ends the job as failed. It gave a
  `SomeHeldJob`, and `Worker.refused` the refusals.
- **Breaking:** a held job has no `start`: claiming it is what starts it. Its
  `complete` and `fail` give a `JobReply` once the queue has answered, and say
  the end again until it does, where they returned once it was sent. A held job
  has no `cancel`: asked to stop, it says `release`. Its `annotationId` is gone,
  its `attempt` is a `JobAttempt`, and `cancelled` turns true as well when the
  queue no longer has the job held in this attempt (protocol#328). A second end
  throws a `TransportError`, `error`, where it threw a `WorkerError`, which has
  `InvalidClaimOptions` alone.
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** `Job.cancel` takes last what it was done with, and answers with a
  `JobReply` (protocol#328).
- **Breaking:** a `MarkJobDone` states what was found, `markJobDoneFound`, and
  not what was persisted, and a `YieldJobDone` names no resource: what was made
  for the job says what the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and its instrument is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  attempt beside the job, as `putBinaryRequestAttempt` and
  `putAnchoredTextRequestAttempt` do (protocol#328).
- **Breaking:** `Mark.annotation` takes a `MarkAnnotationRequest`, which has what
  a `CreateAnnotationRequest` has, and the job and the attempt the annotation is
  for, where it is for one (protocol#332).
- **Breaking:** the units of `Xynolog.State.Mark` and `Xynolog.State.Yield` hold
  the `job` as it stands, which `dismissJob` lets go of, in place of its id, its
  progress and its outcome, and `requestDelegate` and `generate` take whom it is
  asked of. `newMarkStateUnit` takes no `RetryOptions`: the unit reads no clock
  (protocol#328).
- **Breaking:** `BusRequestCode` has `BusRequestNotRegistered`, of a claim by a
  worker the queue was not told of, and no `BusRequestUnauthorized`: no account
  is refused a claim for what it is (protocol#328).
- **Breaking:** an `EngineEntry` and an `EngineWithLimits` have no jobs:
  `Job.workers` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** `Worker.commit` sends a batch nobody answered for again, for up
  to two minutes, twice `claimOptionsMarkCommitTimeoutMs`, where it asked
  whether the batch's last annotation was on the record (protocol#302). The new
  `claimOptionsMarkCommitAgainMs` states how long it waits before it sends one
  again after a failure other than a timeout. A `mark:commit-ok` that cannot be
  read is still no yes: the batch is sent again, once, where the commit failed
  at once. `Worker.complete`, `Worker.fail`, `Worker.release` and `Worker.stop`
  end a commit that waits, which fails as `BusRequestClosed`, where they waited
  for it. `DurabilityEvidence` is gone, and with it the `durability` members,
  such as `markJobCompleteCommandDurability` and `jobFailCommandDurability`.
  `jobCommitChannels` names the replies of `mark:commit` alone, so a worker that
  asks for an annotation names `browse:annotation-result` and
  `browse:annotation-failed` itself.
- **Breaking:** Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`,
  which `SupportedMediaType` gains as `SupportedMediaTypeAudioMp4`. A `case`
  that names every one names it too.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `MarkArchiveCommand` has no `markArchiveCommandStorageUri` and
  no `markArchiveCommandKeepFile`, and `MarkUnarchiveCommand` has no
  `markUnarchiveCommandStorageUri`. `Mark.archive` and `Mark.unarchive` never
  sent one. The service text `archivistMessagesRefusalsUnarchiveWithoutFile` is
  gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `Yield.resource` and `Yield.createFromToken` fail for such a place, and a
  generation that names one fails once its content is made.
  `Xynolog.ServiceTexts` gains the words of the refusal,
  `archivistMessagesRefusalsStorageUriHidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `Xynolog.ServiceTexts` gains the words of the refusal,
  `archivistMessagesHttpContentRangeNotSatisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `annotationOfSpan` and `annotationOfResource` take no generator, and
  `PutBinaryRequest` and `YieldCreateCommand` have none. An annotation that
  states an `annotationCreator`, an `annotationGenerator`, an
  `annotationWasAttributedTo` or an `annotationInstrument` of its own is
  refused. What a generator's `agentSoftwareProvider`, `agentSoftwareModel` and
  `agentSoftwareParameters` said, an `Instrument` says in its
  `instrumentProvider`, `instrumentName` and `instrumentSettings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `AgentSoftware` has no `agentSoftwareProvider`, `agentSoftwareModel` or
  `agentSoftwareParameters`, and `AgentPerson` no `agentPersonNickname`,
  `agentPersonEmail`, `agentPersonEmailSha1` or `agentPersonHomepage`; neither
  has additional properties. `AgentOrganization` is gone. `agentSoftwareId` and
  `agentPersonId` are required. The generator of an `Annotation`, a
  `ResourceDescriptor` and a `ResourceCreatedPayload` is one `Agent`, never a
  list, and a `ResourceClonedPayload` has one; both payloads always state the
  generator, the creator and `wasAttributedTo`. This SDK refuses an agent that
  has any other member, as a log written by an earlier release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `PrincipalProfile`, `SessionJoined` or
  `SessionLeft`: the gateway refuses an emit of one.
- **Breaking:** each call that takes an instrument takes one argument more,
  last: `Nothing` where there is none to state (protocol#279). A record built
  whole states the instrument it gained, such as `putBinaryRequestInstrument`
  and `markCommitCommandInstrument`, and one built by position shifts.
- Of the refusals in `Xynolog.ServiceTexts`,
  `archivistMessagesRefusalsAnnotationWithProvenance` takes the place of
  `archivistMessagesRefusalsAnnotationWithCreator`,
  `archivistMessagesRefusalsExecutorNotSoftware`,
  `archivistMessagesRefusalsGeneratorNotExecutor`,
  `archivistMessagesRefusalsMultiAgentAnnotation` and
  `archivistMessagesRefusalsMultiAgentCreate`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` has a
  `createFromTokenOptionsStorageUri`, after its content, and
  `Yield.createFromToken` sends it as it is given. The SDK made the place from
  the clone's title, at the root of the working tree, so two clones with one
  title shared a file, and a title with no letter a to z and no digit failed.
  `storageFileName` of `Xynolog.MediaTypes` makes a file name from a title, for
  a program that proposes a place.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave `()`. `addEntityType` gives `True` for a type the
  knowledge base did not have, and `addTagSchema` for a schema that is new or
  differs from the one under its id; each gives `False` where there was nothing
  to change. `addEntityTypes` gives the types that were new, in the order they
  were given. An Archivist that does not say is refused.
- **Breaking:** an add that changes nothing is not recorded, and
  `frame:entity-type-added` or `frame:tag-schema-added` does not follow it
  (protocol#296). Go by what the call gives, and do not wait for the event.
- **Breaking:** the record has a log for each resource, one for the vocabulary,
  and one for each person and agent, where the last two shared one under
  `__system__` (protocol#296). `ArchivistLayoutStreams` takes the place of
  `ArchivistLayoutEventStream` and `ArchivistLayoutSystemStream`,
  `ArchivistLayoutProjections` that of `ArchivistLayoutSystemProjections`, and
  `ArchivistLayoutStreamsResourceTree` that of
  `ArchivistLayoutEventStreamTree`. An `ArchivistStream` has the
  `archivistStreamName` of its log, where it had an `archivistStreamResourceId`.
  `SmelterApplied` and `WeaverFolded` state which kinds of log each service
  follows, as `smelterAppliedFollows` and `weaverFoldedFollows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `Xynolog.ServiceTexts`,
  `archivistLayoutStreamsResourcePath` takes the place of
  `archivistLayoutEventStreamPath`,
  `archivistMessagesHttpResourceEventsBadRequest` that of
  `archivistMessagesHttpEventsBadRequest`, and
  `archivistMessagesHttpResourceEventsReadFailed` that of
  `archivistMessagesHttpEventReadFailed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `Yield.resource` and `Yield.createFromToken` fail as `conflict` for a place
  where a file of other bytes is, or where a resource has one, though it be
  archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `Xynolog.ServiceTexts` gains the words of the refusals,
  `archivistMessagesRefusalsStorageUriTaken`,
  `archivistMessagesHttpUploadPlaceEmpty` and
  `archivistMessagesHttpRepresentationPlaceEmpty`.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): `getReferencedByResponseReferencedBy` holds
  `IncomingReference`s, each an `AnnotationReference`, which takes the place of
  `GetReferencedByResponseReferencedByItem`, or a `ConversationReference`. Each
  says which it is by its kind, and a reply whose references have none is
  refused.
- **Breaking:** a `ContentTransport` has a `putMessage` and a `putGivenText`,
  after its `putRepresentation`, and a `getConversation` and a
  `getConversationRun`, after its `getAnchoredText` (protocol#303). A
  `BrowseResourcesRequest` states its
  `browseResourcesRequestMadeForConversation`, and a `ResourceDescriptor`, a
  `ScoredResource` and a `ResourceCreatedPayload` what each was made as, so a
  record of any of them built whole states it.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential (protocol#303).
- **Breaking:** the address a media player, an `<img>` or a download link is
  given opens one file of a resource (protocol#314). `Auth.mediaUrl` takes the
  place of `Auth.mediaToken`: it takes the resource and the checksum of the
  file, and gives a `MediaUrl`, whose `mediaUrlUrl` is the whole address, under
  the client's base URL, where `Auth.mediaToken` gave a token to make one of. It
  is good for as long as `mediaUrlExpiresInSeconds` says, counted from when it
  was asked for, and each call asks for a new one. `AuthNamespaceMediaUrl` takes
  the place of `AuthNamespaceMediaToken`, and a `GatewayOperations` has a
  `getMediaUrl` where it had a `getMediaToken`. `MediaTokenRequest` gains its
  `mediaTokenRequestChecksum`, `MediaTokenResponse` its
  `mediaTokenResponseExpiresInSeconds`, and `GatewayMediaTokenClaims` its
  `gatewayMediaTokenClaimsChecksum`, a `GatewayMediaTokenClaimsChecksum`, whose
  text `gatewayMediaTokenClaimsChecksumText` gives, so a record of any of them
  built whole states it. It needs a gateway of the same Protocol: an answer that
  does not say how long its token is good for is refused.
- **Breaking:** the sdk conformance driver takes `media-url`, with a `resource`
  and a `checksum`, in place of `media-token`, for Protocol's
  `sdk/wire/media-url` (protocol#314). `ConformanceStepBackendBackend` gains
  `ConformanceStepBackendBackendAddressOpened`, and `Xynolog.ServiceTexts` a
  function for the checksum a media token states,
  `gatewayMediaTokenClaimsChecksum`.
- `Mark.delegate` and `Yield.delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a
  drop, an announcement was refused, or the queue let go of the job. An ask that
  failed and may yet be answered is made again after `jobAskAgainMs`.
- **Breaking:** the `jobErrorJobId` of a `JobError` is a `JobId`, where it was a
  `Maybe JobId` (protocol#309), and its `jobErrorMessage` a `Text`: a job that
  failed says why. It has no `jobErrorDeadlineMs` (protocol#328).
- **Breaking:** the `jobStatusPollMs` of `ClientTiming` is `jobAskAgainMs`, and
  how long `Xynolog.State.Jobs` waits to list again after a failure that may
  pass, as before (protocol#309).
- **Breaking:** `channelFacts` takes the place of four tables of
  `Xynolog.Channels`. `channelSchemas` gave a channel's `channelFactsValidate`,
  `persistedEventPayloads` the `storedEventShapePayload` of an event of the
  record, and `channelIsScoped` whether its `channelFactsAudience` is
  `ChannelAudienceScoped`. `channelSchema` gave the name of its payload's type,
  which its `channelFactsShape` gives, as the component a schema or an envelope
  is of.
- `globalChannels` and `scopedChannels` name the channels they did, in the order
  of the bus registry's event map.
- **Breaking:** `Browse.resourceAnchoredText` reads the text from the resource's
  files, and never waits (protocol#307). It is one request, for the resource with
  `Accept: application/vnd.xynolog.anchored-text+json`, and the knowledge base
  chooses the text that was read from the display's present bytes (protocol#339).
  An answer is never `unknown`: a resource nobody has is a request that fails.
- `Browse.resourceGraph` asks for the resource with `Accept: application/ld+json`
  (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A held job's `YieldDescription` and the params of a
  `YieldJobDescription` are each a `YieldJobParams`, which is a
  `GenerationJobParams` or an `AnchoredTextJobParams`, and a `yield` job's
  result may be an `AnchoredTextJobDone`.
- **Breaking:** a `YieldJobFilter` has params, which say what the jobs it admits
  yield and, of a text, from which media type (protocol#308).
- **Breaking:** the engine of a `WorkerEngineHealth` may be `Nothing`: a
  worker's engine that reads files for their text has no model. A
  `WorkerEngineConfig` is one of the two (protocol#308).
- **Breaking:** an `ExtractionMethod` may be `ExtractionMethodTranscribed`, a
  text somebody wrote out, and is no longer `ExtractionMethodTextPassthrough`
  (protocol#307). The anchored text's own type,
  `application/vnd.xynolog.anchored-text+json`, is a `SupportedMediaType`.
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `BusResumeGapReasonNoLastEventId`. The client asks once more for what it
  holds of the resource, and resumes from there afterwards. It learns the same
  way of what was recorded while its stream was down, or while nobody observed
  the resource, where nothing had come on the scope before. That gap carries
  no `lastEventId`, so `busResumeGapLastSeenId` of a `BusResumeGap` is a
  `Maybe Text`. `busResumeGapMetadata`, a `Maybe BusResumeGapMetadata`, is
  new, and its `busResumeGapMetadataSequenceNumber` is the last event the gap
  stands for.
- **Breaking:** a record built whole states each member it gained, and one
  built by position shifts: `StackStartParams` and `StackStopParams` their
  worker, after their group, `LogRecord` its worker, after its service,
  `ServiceStatus` its worker, after its role, `LogsFollowParams` its worker,
  last, and `WorkerPoolSpec` its workers, last (protocol#295).
- **Breaking:** `ControlCode` has `ControlUnknownWorker` and
  `ControlWorkerNameTaken`, so a `case` that names every constructor of it
  names those too (protocol#295).
- A resource's name has at least one character and at most 1,024
  (protocol#338): `putBinaryRequestName` and `createFromTokenOptionsName`, and
  `generationJobRequestTitle`, which the document a job writes is called by.
  What an act was done with is bounded too: at most 16 of `Instrument`, each
  with at most 64 `instrumentSettings`, whose names have at most 64 characters,
  and at most 256 characters in its `instrumentName`, its `instrumentProvider`,
  its `instrumentVersion` and each text among its settings. `engineModel` has
  at most 256 too. A knowledge base refuses what is longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `ExtractionDeclinedReasonLanguageNotTaken`,
  `JobDeclinedReasonLanguageNotTaken` and `SmeltSettledReasonLanguageNotTaken`
  are new. An SDK of 0.8.4 or earlier refuses a reply that says so.

### Removed

- **Breaking:** `Job.pollUntilComplete`, `JobNamespacePollUntilComplete`,
  `JobPollOptions`, `Xynolog.Timing`'s `jobPollMs` and `jobPollTimeoutMs`, and
  the `jobSilenceMs` of `ClientTiming` (protocol#309). `Mark.delegate` and
  `Yield.delegate` give a job's end when it comes, and `Xynolog.State.Jobs` each
  change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `Job.queued`, `Job.progress`, `Job.complete` and
  `Job.fail`, the streams of them, with `JobEvent` and the commands they carried;
  `JobStalled`, of `JobCode`; the stall deadline of a generation, with
  `Delegation.deriveStallDeadlineMs` and the `generationStallFloorMs`,
  `generationStallPerTokenMs` and `generationStallAssumedTokensCount` of
  `Xynolog.Timing`; the `delegateSilenceMs` after which a `Xynolog.State.Mark`
  said a job was quiet; and `Claims.willRetryAfter`, for the dispatcher alone
  decides whether a job is tried again. `Job.announce` gives each job as it
  stands.
- **Breaking:** `Job.newJob` (protocol#328). A client has its own, `Client.job`.
- **Breaking:** the realm's role `xynolog-worker` (protocol#328): the queue asks
  who a worker is, and for no role.
- **Breaking:** `Xynolog.Discovery` and `Xynolog.Http.Discovery`
  (protocol#317). They read the document a launcher wrote of the knowledge
  bases it manages, for Xynolog's web app, and both are gone. The document's
  types leave `Xynolog.Types` with them: `DiscoveryDocument`, `DiscoveryState`,
  `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so do
  `ClientDiscoveryAbsent`, the table of those reasons, and
  `Xynolog.Timing.discoveryIntervalMs`. What a launcher manages is its control
  API's to say, in a `KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317): `ServiceRoleBrowser`
  and `SettingsPathParamsDocumentBrowser`, and its stack document's types,
  `Browser` and `BrowserSpec`. A launcher released before this still names the
  role in its status, so a program that reads one moves with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): the route `GetResourceJsonLd`. A resource's own
  address gives its description to who asks for `application/ld+json`, by the
  route `GetResourceRepresentationAsLdJson`. Of the Archivist's routes,
  `ArchivistGetResourceJsonLd` is `ArchivistGetResourceContentAsLdJson`, at
  `/resources/{id}/content`; and `archivistMessagesHttpJsonldNotFound` goes,
  whose place `archivistMessagesHttpContentNoResource` takes.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `AnchoredTextEntry` and the other types of an entry, its stamp and its
  write; the reason `unknown` for a text's absence; `Xynolog.Timing`'s
  `anchoredTextReaskMs` and `generatedTextAsksCount`; the channels
  `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfsAtOnce` and
  `anchoredTextDir` of the services' settings; the functions for what is gone;
  and the span `content.get_anchored_text`.

### Fixed

- A reply can no longer be lost while the client replaces its stream, as it
  does when it takes up a resource's scope. Both streams carry a reply then,
  and the first to read it marked it as delivered before delivering it. If the
  old stream was closed in between, the new one had already skipped the reply,
  and the request timed out. An event is now marked as it is delivered, and the
  other stream waits until then.
- A refused frame that both streams carry is told to its readers once, and one
  that names no channel is reported once. Each was told twice.
- A registry can be closed while it is still opening a session. Its close ended
  the opening and then threw `Registry is closed`, as if the opening had failed.

## 0.8.4

### Added

- `Xynolog.Refusals.said`: what every SDK says of a `Fault`, in the words of
  Protocol's `client/fault-words.json`. It was internal. A service can refuse
  its settings document in the words a transport refuses an answer in.
- `Xynolog.ProtocolData`: Protocol's printed tree, laid at the root a caller
  names, read as types. A function for each table reads it as its type:
  `Xynolog.Types`' type of it where the SDK has one, else a type the module
  declares from the table's model. A row that states a member its model does
  not, or a constant other than its model's, is refused. `schema` reads a
  schema by its `$id`, of `schemaIds`; `openapi` and `archivistOpenapi` read
  each OpenAPI document, bundled; and `sdkSuite` and `workerSuite` read each
  case of the conformance corpus as a `CorpusCase`. `tables` lists every
  table, with its loader's read of it written back as JSON and the file as
  JSON. The SDK's own tests read the tree only through it.
- `Xynolog.KnowledgeGraphViews.deriveViews`: the views of a knowledge graph's
  main resource, read off the graph: its connections, the resources that cite
  it (`knowledgeGraphViewsCitedBy`, `knowledgeGraphViewsCitedByCount`) and the
  entity types of the other annotations on it
  (`knowledgeGraphViewsSiblingEntityTypes`), as the generated
  `KnowledgeGraphViews`, of `GraphConnection`s and `GraphCiter`s. Each one's
  `ResourceId` is a `ResourceId`, so it answers `Left` on a citer or a
  connection's target that is no resource's id. Protocol's
  `librarian/derive-views-cases.json` holds it.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `ConformanceHeldJob`, with its `description` of either verb:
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
  kind of id. `Xynolog.Identity.kbDid` returns `Either String KbDid`, the type
  `LibrarianHealth`, `SmelterHealth` and `WeaverHealth` take for `kb`, where it
  returned `Either String UserId`. `KbDid` is made by `mkKbDid`, which refuses
  text that is not `did:web:` and a domain, and read by `kbDidValue`; its
  constructor is no longer exported.
  `connectionIdentityDid` is a `KbDid`. At Protocol d4dc079 (protocol#198),
  so are `newKnowledgeBaseDid`, `knowledgeBaseDid`, `discoveredKBDid`,
  `codespaceRootDid`, `localRootDid`, `knowledgeBaseStatusDid`,
  `expectedDid`, `beginAuthorizationOptionsExpectedDid`, `signedInExpectedDid`,
  `pendingAuthorizationExpectedDid`, `kbReadVerdictConflictObservedDid`, and
  `kbIdentityConflictExpectedDid` and `kbIdentityConflictObservedDid`, where
  each was `Text`.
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
  `Xynolog.ProtocolData`'s `BusRegistryTable` gains
  `busRegistryTableMayEmit`, `annotationsRegionCases` reads the new table,
  and `Xynolog.ServiceTexts` gains `gatewayMessagesMessagesNotEmitted` and
  `gatewayMessagesMessagesEmitForbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- **Breaking:** a received or kept JSON text holding a number past the
  greatest double, as `1e400`, `-1e400` or an integer of 400 digits, wherever
  it holds it, is no JSON off the stream as well as on it (TRANSPORT-CONTRACT
  § The transport): `Xynolog.WireJson.readJson` answers `Left`, naming the
  number, as it did for `1e9223372036854775808`. A response's body holding one
  fails as `malformed`; a kept cache document keeps nothing, the good entries
  beside it neither; a read of the sign-in store fails as one of a file that
  is not a JSON object does; a token whose claims hold one has no claims, so
  no `exp`; an issuer's answer is read as no JSON; and a discovery document is
  `NotJson`. It was read, the number held as aeson's `Scientific`, and only a
  later write of it was refused: a kept document's other entries were kept, a
  device code whose `expires_in` was `1e400` never expired, and the sign-in
  store's read failed naming the number. The greatest finite double,
  `1.7976931348623157e308`, is still a number. A string holding a raw
  character below U+0020, in a value or a member's name, was already no JSON
  at each of these readers, as aeson reads it.
- **Breaking:** an annotation's id refuses a body holding a whole number
  past 2^53 (9007199254740992) in magnitude, at the exact value its
  `Scientific` holds and whether or not a double holds it
  (`9007199254740993`, `9007199254740993.0`, `9.007199254740993e15`,
  `9007199254740994`, 2^63, `1e21`, or a `Double` 9007199254740994 given as
  `toJSON`): no id is derived, and the derivation answers `Left`, as it does
  for a number that is not whole. Before, it wrote the number's digits, and
  a number whose exponent is vast, as `1e999999999`, was expanded; it is now
  refused without being expanded. One from -2^53 to 2^53 is its digits as
  before, however it is written. The builders' bodies hold no number, so no
  builder meets the refusal. `Xynolog.ProtocolData.AnnotationsIdCasesCasesItem`,
  a case of Protocol's `annotations/id-cases.json`, is
  `AnnotationsIdCasesCasesItemDerived`, a case with its `id`, or
  `AnnotationsIdCasesCasesItemRefused`, one whose body is refused.
- Protocol 88fd682 (protocol#221): an account has one token in a process.
  `Xynolog.ProtocolData.ClientClockCasesSubject` gains
  `ClientClockCasesSubjectSharedAccountToken` and
  `ClientClockCasesSubjectRefusedAccountToken`, Protocol's clock cases of an
  agent and another client of its `ServiceToken` signing in on one grant, and
  of a token that falls due or is refused renewed for both by one; the SDK's
  tests run them. An agent's session already renewed its token by naming the
  one it holds to `Xynolog.ServiceToken.renew`, so nothing the SDK does
  changes.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Neo4jUri` is new: the type of `Neo4jGraphConfig`'s `uri` and of a knowledge
  base's external graph store's, each a string before. `NeptuneGraphConfig`
  and `GraphConfig`'s Neptune variant are gone, and Protocol's graph codec
  cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `Xynolog.ProtocolData.graphStoreCases`
  reads Protocol's new `graph/store-cases.json`, what a graph store answers
  after a history of writes, as `GraphStoreCasesTable`. No SDK reaches a graph
  store, so the SDK runs none of its cases. protocol#223 and protocol#224
  change nothing the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `workerMessagesFactory` is new, of
  `WorkerMessagesFactoryItem`: the refusals of the factory that makes an
  engine's client. So are `workerMessagesSaid`, of `WorkerMessagesSaidItem`,
  and `workerMessagesStopDetails`, of `WorkerMessagesStopDetailsItem`: the
  words an Anthropic refusal's `{said}` and a withheld answer's `{why}` are
  made of. `Xynolog.ServiceTables.librarianMessages`, a `LibrarianMessages`,
  holds the words of the Librarian's refusals to start.
  `Xynolog.ServiceTables.inferenceProviderKeys`, an `InferenceProviderKeys`,
  says of each provider, by its name, whether it takes a key (`always`,
  `where-set` or `never`) and what it is called, each an
  `InferenceProviderKeysProvidersValue` whose
  `inferenceProviderKeysProvidersValueKey` is an
  `InferenceProviderKeysProvidersValueKey` and whose
  `inferenceProviderKeysProvidersValueCalled` is a text.
  `Xynolog.ProtocolData.librarianMessages` and
  `Xynolog.ProtocolData.inferenceProviderKeys` read the two tables from
  Protocol's tree. `Xynolog.ServiceTexts` gains a function for each new text:
  the factory's, such as `workerMessagesFactoryKeyRequired called`; the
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
  `Xynolog.ServiceTables.weaverMessages`, a `WeaverMessages`, holds the
  Weaver's, and `Xynolog.ProtocolData.weaverMessages` reads it from Protocol's
  tree. `Xynolog.ServiceTexts` gains a function for each placeholder of a
  logged field, `weaverMessagesLogged*`, such as
  `weaverMessagesLoggedRebuildMalformedFieldsError fault`. What the SDK says
  of the first fault of a value it refuses is generated from Protocol's new
  `client/fault-words.json`, word for word what it was. The SDK types no table
  of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `Xynolog.Gather`'s `referencedBy` takes a `Maybe ReferencedByFilters`,
  of a motivation, an offset and a limit, after the resource, and answers a
  `Query GetReferencedByResponse`, where it answered the list of them all. A
  page has 50 of them where no limit is stated, and 100 at most, and its total
  counts them all. The live query is kept per resource and filters, and an
  event that asks again for what refers to a resource asks again for each page
  of it held. The `browse_related` tool takes `limit` and `offset`, and answers
  `total`, `offset` and `limit` beside its page. A `GatheredContext` states the
  most nodes, edges, related texts, similar passages, suggested references and
  entity types it holds: one with more is refused as malformed, as is any
  object with more members than its schema's `maxProperties`, which the SDK now
  reads.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `Xynolog.ServiceTexts` gains a function for each
  new text: its three errors, such as `workerMessagesErrorsPdfUncompiled said`,
  what is said of a compile that was ended, and the fields of its logged rows.
  `Xynolog.Timing.pdfCompileTimeoutMs` is how long one run of the `typst`
  program may go on. The worker's prompt cases hold a prompt that asks again
  for a PDF whose source did not compile, with what it hands back
  (`WorkerPromptCasesRepair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `LibrarianMessages` gains
  `librarianMessagesLogged`, and `Xynolog.ServiceTexts` a function for each
  text a row fills, such as `librarianMessagesLoggedTextScoresFieldsResources`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `serviceEnvironmentBootRefusalsRefusalsInvalid` of `Xynolog.ServiceTexts`
  writes that line, and its last parameter is `fault`, where it was `members`:
  the document's first fault in the words of Protocol's
  `client/fault-words.json`, in place of a line for each way the document is
  not its schema's. A call that gives its arguments by position still compiles,
  and says the wrong thing until it is given the fault. The functions that
  wrote those lines are gone: `serviceEnvironmentBootRefusalsMembersMissing`,
  `serviceEnvironmentBootRefusalsMembersUndeclared`,
  `serviceEnvironmentBootRefusalsMembersOther`, `workerMessagesReasonsMissing`
  and `workerMessagesReasonsOther`. So are `workerMessagesBootInvalid` and
  `librarianMessagesBootInvalid`:
  `serviceEnvironmentBootRefusalsRefusalsInvalid` writes a Worker's refusal,
  given `worker` and `WorkerConfig`, and a Librarian's, given `librarian` and
  `LibrarianConfig`. The types `ServiceEnvironmentBootRefusalsMembersItem` and
  `WorkerMessagesReasonsItem` are gone with the field
  `serviceEnvironmentBootRefusalsMembers` and the field
  `workerMessagesReasons`. The table of the shared refusals lists the Smelter
  among its `services`, and the Weaver's `boot` has the rows `unnamed`,
  `unreadable`, `not-json`, `invalid` and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `Xynolog.ServiceTexts` gains a function
  for each text a row fills, such as
  `workerMessagesLoggedClaimDeclinedFieldsDomain`.
  `Xynolog.Timing.inferenceTimeoutMs` is how long a worker gives one
  generation, and `Xynolog.Timing.inferenceHeartbeatMs` how often it says again
  where a detection stands while it awaits one.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `Xynolog.ServiceTexts`, `workerMessagesErrorsRefused`
  is the error of a generation a provider refused, given what the provider is
  called, the status and the message, in place of
  `workerMessagesErrorsOllamaRefused`, `workerMessagesErrorsAnthropicRefused`
  and `workerMessagesSaidAnthropic`. `workerMessagesErrorsLimitsRefused`,
  `workerMessagesErrorsLimitsUnanswered` and
  `workerMessagesErrorsLimitsUnstated` are the errors of learning a model's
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
  `inferenceProviderKeysProviders` in `InferenceProviderKeys` are each an
  inference provider, a string before.
- Protocol ce5d8f8 (protocol#245): `Xynolog.ProtocolData.inferenceDriverCases`
  reads Protocol's new `inference/driver-cases.json`, what a driver of Google,
  OpenAI or Together sends and how it reads each answer, as
  `InferenceDriverCasesTable`. No SDK calls a provider, so the SDK runs none of
  its cases. `ServiceTelemetryTelemetryMetricsItem` gains
  `serviceTelemetryTelemetryMetricsItemUnit`, what a metric's values are in.
  `Xynolog.Timing.inferenceLimitsTimeoutMs` is how long a service asked for its
  engines' limits waits for what a provider says of one.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. The `job` rule of
  `Xynolog.Tables.retryRules` lists the status.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `LibrarianHealth` requires `librarianHealthStream`,
  `librarianHealthStores` and `librarianHealthModels`: the state of its stream
  of the bus, and how the last thing it asked of each store and of each model
  ended, as `LibrarianStoreAsked` and `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256):
  `Xynolog.ServiceTexts.librarianMessagesBootSchemaUnheld` is a Librarian's
  refusal to start with a model that holds no reply to a schema.
  `Xynolog.Timing.inferenceSchemaTimeoutMs` is how long one that starts waits
  to learn whether its models hold a reply to a schema.
  `Xynolog.ServiceTables.librarianPlaces` is `librarian/places.json`, how many
  requests of a channel it answers at once and how many wait, and
  `Xynolog.ServiceTexts.librarianMessagesFailuresBusy` is what it says to one
  more. The other messages it logs of its own have a function for each text
  they fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `Xynolog.ProtocolData.identifiersLinkCases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as
  `IdentifiersLinkCasesTable`. The SDK writes and reads no link yet, so it runs
  none of its cases.
- Protocol 1e7bd6e (protocol#257): `inferenceLimitsContextTokens` is the most
  input a model takes, which is its window but for a model of OpenAI's or
  Together's that the model catalogue says reads less.
  `InferenceDriverCasesModelsValue` gains
  `inferenceDriverCasesModelsValueMaxInputTokens`, the most input a case's model
  reads, where the case states it.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- An emit or an upload made inside a span the installed tracer dropped is
  sent in that span's trace, unsampled. hs-opentelemetry begins a dropped
  span's child with no span id, so the SDK's `bus.emit` and `content.put`
  spans inside it had no trace for the request to carry. A worker that runs
  a job in a span of its own, under a sampler that drops every span, sent the
  job's messages in no trace (WORKER-CONTRACT T1, `job-trace-dropped`).
- A held job sends every message in its own trace, the one `Worker.trace`
  states, whatever trace the code sending it runs in (WORKER-CONTRACT T1):
  `job:start`, `job:report-progress`, `job:checkpoint`, `job:complete`,
  `job:fail`, `job:cancel`, `mark:commit`, and the
  `browse:annotation-requested` question an unacknowledged commit asks. A span
  of the job's trace that is active where the message is sent is kept, so a
  worker's own spans for the job still nest; otherwise the message goes in
  the job's trace, continuing its carrier. Code serving something else, in a
  span of another trace, sent the job's messages in that trace, and code in
  a dropped span's child, which has no span id, sent them in none
  (`job-trace-elsewhere`).
- The conformance worker driver decodes a claim's options without the
  request's `id` and `op`, which the checked reader refuses. It had refused
  every claim, so it failed each of Protocol's worker cases.
- `crypton-x509` is 1.11.1 or later, past HSEC-2026-0019. Before 1.11.1 it
  re-encoded a signed object to find the bytes its signature covers, so
  differently encoded copies of a certificate kept a valid signature, each
  with its own fingerprint. The SDK depends on `crypton-x509 >=1.11.1 &&
  <1.12`, and its freeze moves `crypton-x509` to 1.11.1,
  `crypton-x509-store` and `crypton-x509-system` to 1.10.2,
  `crypton-x509-validation` to 1.11.0, and `tls` to 2.6.5: 2.5.1 admits no
  `crypton-x509` past 1.10.
- An emit, request or upload made in a dropped span's child, at any depth,
  is sent in the dropped span's trace, unsampled, as one made in the dropped
  span is (EVENT-BUS § Trace context on a relayed frame). hs-opentelemetry
  begins a dropped span's child in its parent's trace with no span id, and
  the SDK sent it in no trace; it now writes it with a span id drawn for it.
  A held job's message sent in such a child of the job's trace is sent there
  too, unsampled, and no longer gives way to the job's carrier.

## 0.8.3

### Added

- `Xynolog.SchemaTexts`: the texts a service or the launcher validates
  against, each JSON as Protocol states it. `gatewayOpenApi` and
  `archivistOpenApi` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `serviceSchemas` is the component schemas and the
  services' own, as JSON Schema draft 7. `controlSchemas` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `stackSchemas` is the same for a stack document, and
  `stackKindSchemas` gives the `$id` of each kind's schema, with the project
  file's by its title. Each table is a list of pairs, in Protocol's order.
- `Xynolog.Control`: a method's `controlMethodParamsSchema` and
  `controlMethodResultSchema`, and a notification's
  `controlNotificationParamsSchema`, the `$id` of each schema it is read
  against. `controlErrorDataSchema` is the error data's.
- `Xynolog.Archivist.Routes.archivistConnectSeconds` and
  `archivistReadSeconds`: how long a caller waits for the Archivist, its
  document's `x-xynolog-limits`.
- `Xynolog.McpTools`: `mcpTools`, every tool `xynolog mcp` serves, in the
  order `tools/list` gives them. Each `McpTool` states its name, title and
  description, the client surface methods it calls, its `readOnlyHint` and
  `destructiveHint`, and its input schema and output schema (`Nothing` where
  it answers in text alone), each JSON text whose references name its own
  `$defs`.
- `Xynolog.Types`: `McpTools` and its parts, the type of Protocol's
  `mcp/tools.json`.
- `Xynolog.Channels.channelSchemas`: each channel, by its name, and the
  component schema the gateway validates a payload emitted on it against,
  `Nothing` where it validates none, for every channel of Protocol's
  `bus/registry.json`. Not `channelSchema`, which names the component a
  channel's payload is read as.

### Changed

- `ControlMethod` and `ControlNotification`, which 0.8.2 added, have the
  fields that state their schemas' `$id`s: a value built with their
  constructors states them.

## 0.8.2

### Added

- `Xynolog.ErrorCodes.codeVocabularies`, each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `Xynolog.Tables.controlServiceGroups`, Protocol's
  `control/service-groups.json`: the group each service role is in, as `xynolog
  status` shows them together and `--group` starts and stops them, each group's
  roles in the order status reads them.
- `Xynolog.Bus.answer`, the wire's `answer(operation, asked, handle)`: a
  service answers one request of an operation, as `frames` or `heard` read
  it, under its correlation id, as `bus/answer-cases.json` states. The
  handler, `Delivered input -> IO (Either CommandError output)`, runs in the
  request's trace; `Right` goes on the result channel, `Left` on the failure
  channel as it is, and an exception it throws there as a `CommandError` of
  its `displayException`; an asynchronous one is thrown on. A failure states
  again what `operationFailureNames` names, as the request states it. A
  refusal is never handled: it is answered with its first fault when it
  carries a correlation id and states what the failure names, and otherwise
  not at all. `answer` throws what the send throws.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `Xynolog.ServiceTables.librarianFollowed`,
  `Xynolog.ServiceTables.smelterApplied` and
  `Xynolog.ServiceTables.weaverFolded`, and the messages more than one service
  logs are `Xynolog.ServiceTables.serviceTelemetryMessages`. A confirmed
  knowledge base is logged from that shared row, so
  `Xynolog.ServiceTexts.serviceTelemetryMessagesLoggedConfirmedFieldsDomain`
  and its `did` beside it take the place of
  `workerMessagesLoggedConfirmedFieldsDomain` and its `did`. The logger's
  simple line states its {message}, so
  `Xynolog.ServiceTexts.serviceTelemetryLogLinesLoggerSimple` fills it.
- `Xynolog.ServiceTexts`, a new public module: a function for each text of
  the services' tables that is filled, beside `Xynolog.ServiceTables`. Each
  of the text's placeholders is an argument, in the order they appear
  (`archivistMessagesRefusalsUnassignedJob channel jobId resourceId`), and a
  text with none is a `Text`. An event file's number is a `Natural`, written
  in the table's `digits`.
- The Librarian's answer formats (protocol#157),
  `Xynolog.ServiceTables.librarianAnswerFormats`, a `LibrarianAnswerFormats`,
  with the other tables the services keep to: the schema of one element a
  prompt asks a model for, by the prompt's name (`score`,
  `reference-suggestions`), as it is sent: the schema's body, without its
  `$schema` and `$id`.
- `Xynolog.Bus.heard`, Protocol's `bus.heard` (protocol#156): what a typed
  read of a channel gives for one thing its transport carried. A program
  that reads several channels as one stream, in the order they were
  delivered, reads each frame as its channel's with it. What names another
  channel throws `TransportError` (`error`).
- `Xynolog.Telemetry.inTrace`, a new public module and function, runs an
  application's own work in a trace the SDK hands it: a frame's `frameTrace`
  or a held job's `Worker.trace`, given as a `Maybe TraceCarrier`. A span
  begun inside it is a child of the carrier's span. The carrier is read as W3C
  Trace Context, whatever propagator the application installed, or none, as
  the SDK reads it. The carried span takes the place of the caller's in the
  caller's context, whose baggage and other values the work keeps. With no
  carrier, or one W3C Trace Context does not read, the work runs in the
  caller's context unchanged. The other SDKs offer the same: Go `Continuing`,
  Python `continuing`, Rust `continued`, TypeScript `withTraceparent`, Swift
  `continuing(_:_:)`, Kotlin `continuing`. Inside the SDK, a held job's work
  is now layered the same way onto the context it runs in, where it ran apart
  from it. The wire conformance driver opens its job span inside it,
  where it read the job's trace with the installed propagator. A carrier
  whose traceparent is of a version above `00` states a trace only when what
  follows its flags is nothing or begins with `-`, as W3C Trace Context says,
  wherever the SDK reads one: `01-<trace-id>-<parent-id>-01x` states none,
  where hs-opentelemetry's reader read it as a trace.
- `Xynolog.Worker.description`: a held job's params as the worker read them,
  without what the dispatcher adds, typed by its verb: a `Description` that
  is `MarkDescription` with the `MarkJobParams` of a `HeldJob MarkJobResult`,
  or `YieldDescription` with the `GenerationJobParams` of a `HeldJob
  YieldJobResult` (WORKER-CONTRACT R3, Protocol #148). They are the params the
  worker decoded to check them, so whoever holds the job never decodes
  `params` again.
- `Xynolog.Channels.persistedEventPayloads`: each event of the record, by
  its type, and the component schema of the payload it carries, generated
  from the bus registry, as the other SDKs offer a recorded event's payload
  by its channel.
- `Xynolog.Registry` exports `personKey`, the key of the person a did names,
  that a person's kept caches are held under: what a client built by hand
  keeps them for, as every other SDK exports it. The live conformance driver
  keeps under the person key of `did:web:conformance.example:users:driver`,
  as the other drivers do, where it kept under `"conformance"`.
- `CacheState` derives `Show`.
- Each constructor of `DiscoveryAbsentReason` carries what it means as its
  Haddock comment, from Protocol's `client/discovery-absent.json`, as the
  other SDKs' do.
- `Xynolog.Types` exports `JobEventKind`, Protocol's kinds of a delegation's
  event.
- `Xynolog.Timing.Settings` exports `ClientTiming` and `TransportTiming`, the
  records of what a caller may set of the timing a client and a transport keep,
  with the protocol's values of them, `protocolClientTiming` and
  `protocolTransportTiming`.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `Xynolog.Control`: the launcher's control API, a value per method (a
  `ControlMethod params result`) and per notification (a
  `ControlNotification params`), typed by the types of `Xynolog.Types` it
  carries, with the `ControlSender` of `Xynolog.Types` that sends a
  notification.
- `Xynolog.ServiceEnvironment`: every environment variable a Xynolog service
  reads, beside its configuration document, a value of its name
  (`xynologBusLog`). The bus log reads its variable by it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- An enumeration of words has a function that gives each its word
  (`httpEndpointProtocolText`, `jobTypeText`, …).
- `Xynolog.ServiceTables`: every table the services read, each a value of
  the type its own schema states (`jobsBudgets :: JobsBudgets`,
  `serviceEnvironmentVariables`, `gatewayMediaToken`, `archivistLayout`,
  each service's messages, …): every table of a service's area and of
  `service-environment/`, `service-telemetry/` and `jobs/` but the case
  tables, and `bus/reply-bounds.json`.
- `Xynolog.Tables`: the clients' tables no other module carries, each a value
  of the type its own schema states: `localesRegistry` and `retryRules`.
- `Xynolog.Archivist.Routes`: the Archivist's HTTP operations as
  `ArchivistRoute`, typed by what each is asked and answers, with its method,
  path, status, media types and required headers, as `Xynolog.Http.Routes`
  states the gateway's.
- `controlRpc*`, each code of `control/rpc-codes.json`, and `controlRpc` and
  `controlRetryable`: the JSON-RPC code each control error code is answered
  with, and whether a request it failed is worth sending again, generated from
  `control/rpc-codes.json` and `errors/codes.json`.
- `Xynolog.Discovery.discoveryUrlPath`, where a launcher's discovery document
  is, generated from `client/surface.json`.
- `PutBinaryRequest`, the type of Protocol's
  `client/types/PutBinaryRequest.json`, which `Yield.resource` takes.
  `Content.putBinary` takes a `ResourceUploadMetadata` and a `ByteSource`, so
  a body of unknown length, or one larger than memory, is read from its source
  as it is sent.
- The bus log writes a `LINGER` line after the `RECV` line of a frame
  received on a stream a handoff retired, one still read for `lingerMs` after
  its replacement opened: the head with its channel, then the note of
  `service-telemetry/log-lines.json`. Every bus log line's op, head and parts
  are written from that table and the generated `BusOp` and `BusPart`.
- `Xynolog.Channels.operationReplyNames`: what an operation's reply states
  beside its `response`, each a member of its request that the gateway
  states again, generated from the bus registry, from which the other eight
  SDKs derive it too. `Testing.Transport` answers a scripted operation with it.
- `Xynolog.WireJson.readJson`, the SDK's one reader of JSON text, beside
  `wireJson`, its one writer: a number that rounds below the least positive
  double is 0, whatever its exponent, and a bare word, as `NaN`, is no JSON.
  The conformance drivers read each line the harness sends with it, where
  they read it with aeson's own reader.

### Changed

- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord`'s `service` and `LogsFollowResult`'s `services` hold them. A
  `Binary` runs Protocol's `json/binary-cases.json`.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  The HTTP transport's stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `FrameRefusalReasonMalformed` at the
  member that holds it, where it delivered the frame with the number held as
  read. The member is named as any fault's is, an array adding no step
  (`payload.items.share`). A fault of the frame's own is found first, and of
  two such numbers the first the line holds. The `FrameRefusal` goes to the
  channel's readers with no payload, as does any refusal whose payload holds
  such a number, and a request awaiting the frame's correlation id fails at
  once. `1.7976931348623157e308` is delivered.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so the Required table refuses one below
  it, `FrameRefusalReasonMalformed`: a count, size, index or delay below 0;
  an `attempt`, a page, a format version, a sequence number or a `limit`
  below 1; a `RequestId` below -(2^53 - 1). `conformanceFailureStatus` and
  `conformanceStepWireStatus` are `Maybe HttpStatus`, where they were
  `Maybe Integer`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- A content read's bus log line names which read it is beside the resource,
  as the other eight SDKs write it: `"stream": true` for a read as a stream,
  and `"graph"`, `"annotations"` or `"anchoredText": true` for those reads,
  where it named the resource alone. An upload's line names the upload,
  where it is stored and the size its source states (`name`, `format`,
  `storageUri`, `sizeBytes`), where it wrote every member of its metadata.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. `Xynolog.Types` exports it with
  `serviceTelemetryLogLinesBusOpsItemText`, and the bus log names an op by it,
  where it named it by its own `BusOp`.
- A bus log line shows the trace what it says travels in, as Protocol's
  `service-telemetry/log-lines.json` states: an emit's, an upload's and a
  read's, the trace the traceparent it is sent with names; a frame's, the
  trace it is delivered in. A read of a resource's graph, annotations or
  anchored text, and an upload, are written inside their spans, where they
  were written before them. A frame's line no longer shows the `_trace` its
  payload carried.
- **Breaking:** a `number` member is read as the double nearest it, and
  written as ECMA-262's Number::toString writes that double, as RFC 8785
  writes a number and as every Xynolog SDK writes one (protocol#153). One
  read as `3.0`, `-0.0` or `91.50` is written `3`, `0` or `91.5`, where it was
  written back as read. These are written in a new form: a whole number of
  10^21 or more, `1e+21` where it was `1000000000000000000000`; a number below
  10^-6, `1e-7` where it was `1.0e-7`; one from 10^-6 to below 0.1, `0.05`
  where it was `5.0e-2`; one of 10^7 or more with a fraction, `12345678.5`
  where it was `1.23456785e7`; and one no double holds, as the double nearest
  it, `9007199254740993` as `9007199254740992`. Every JSON body and JSON form
  part the SDK sends is written so. An `integer` member keeps the value it
  was read as, laid out the same way.
- **Breaking:** a number a payload carries without reading it, as a member
  of an open payload or an open extension that its model does not name, is
  written as the double nearest it, as a `number` member is (protocol#154),
  where it was written as the value it was read as: `9007199254740993` as
  `9007199254740992`, and `0.10000000000000001` as `0.1`. An integer past
  2^53 in magnitude is so written too, though a `Value` holds it exactly: a
  reader that holds a number as a double does not (I-JSON, RFC 7493 § 2.2).
  `Xynolog.WireJson.wireJson` does it, so a frame's payload emitted again,
  the bus log, a kept value and the sign-in store's file each write such a
  number so. An `integer` member, which Protocol bounds below 2^53, is
  written as its digits, as it was. The number-cases test runs each case a
  second time as a member a frame's payload carries without naming it, read
  by the stream's frame reader and written back.
- **Breaking:** the sign-in store's `tokens.json` is written in the one layout
  every Xynolog SDK writes it in, byte for byte, the text Protocol states
  (protocol#160): each object's members sorted by key at every depth, by
  UTF-16 code unit as RFC 8785 sorts them, a member the SDK does not
  understand among them; each member and item on its own line, indented two
  spaces a level, a member written `"key": value`; numbers as above; strings
  with only the quotation mark, the backslash and the control characters
  escaped, a backspace and a form feed as `\b` and `\f`, where aeson writes
  `\u0008` and `\u000c`; and one newline at the end, as JavaScript's
  `JSON.stringify(value, null, 2)` lays it out. It was written as compact
  text, its members in the order aeson's `KeyMap` held them, with no final
  newline. The store's tests run Protocol's `layout` table: the text written
  for each document, and each file the store never writes over.
- **Breaking:** a read of the sign-in store's `tokens.json` that holds,
  anywhere, a number no double holds, as `1e400`, now fails, as a file that
  is not a JSON object does (protocol#168): `signIn`, `signIns`, a kept
  sign-in's `held`, and the read inside a keep, a renewal or a forget each
  fail with an `IOException`. The file is no document, and the number is
  decided as `Xynolog.WireJson.wireJson` decides it when the store refuses to
  write it. It was read, the number kept as aeson's `Scientific`, and the
  sign-ins beside it given out. The store's tests read the stack back from
  each file the `layout` table says is no document, and that read fails.
- The wire conformance driver's frame line carries the trace the frame was
  delivered in, its `frameTrace`, and none when it was delivered in none
  (protocol#151).
- **Breaking:** `Testing.Transport`'s carrier relays a frame it was given to
  emit back to its listeners in the trace it was sent in, as a gateway
  stamps the trace its request's headers carry. That trace is the active
  span's at the emit, written as W3C Trace Context whatever propagator is
  installed. Before, the echo was in no trace (`frameTrace` was `Nothing`).
  A frame sent in no span still comes back in none, and a scripted reply
  carries none. The Python, Rust and Kotlin testing kits already did this.
- **Breaking:** a trace is read and written as the wire carries one, W3C
  Trace Context, whatever OpenTelemetry text-map propagator the application
  installed, or none (EVENT-BUS § Trace context on a relayed frame). Every
  HTTP request, an emit among them, carries the `traceparent` and
  `tracestate` of the span it is made in, written as W3C Trace Context
  states them, where it carried what the installed propagator injected: with
  none, or one that writes no W3C Trace Context, a request carried no trace.
  Headers other propagators write no longer travel to the gateway, which
  reads W3C Trace Context alone: `baggage` among them, which
  OpenTelemetry's default propagators write beside the trace. What a held
  job sends is sent in the trace the job states, read as W3C Trace Context
  states it, where it was read with the installed propagator, and so was in
  no trace with none installed.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: the constructor
  `ConformanceStepBackendTurnedAwayRefused` holds a
  `ConformanceStepBackendTurnedAwayRefused`, where
  `ConformanceStepBackendTurnedAwayText` held `Text`.
- A service account's client secret form posts the grant the generated
  `ClientSecretFormGrantTypeClientCredentials` names, where it spelled
  `client_credentials` by hand.
- **Breaking:** Every method of every namespace is declared at its type,
  generated from Protocol's `client/surface.json`, and the namespace's module
  exports each type beside its method, named `<Namespace>Namespace<Method>`:
  `Browse.resource :: BrowseNamespace -> BrowseNamespaceResource`. A test
  module names each method at its type, so a method the surface states and the
  SDK lacks fails to compile. A method that took or gave other than what the
  surface states takes and gives what it states:
  - `Frame.addEntityType`, `Frame.addEntityTypes`, `Frame.addTagSchema`,
    `Mark.delete`, `Mark.archive`, `Mark.unarchive`, `Mark.updateEntityTypes`
    and `Bind.body` give `()`, where they gave the reply's payload.
  - `Mark.annotation` gives the `MarkCreateOkResponse`, where it gave the new
    annotation's id.
  - `Match.resources` takes `Maybe ResourceSearchFilters`, where it took
    `Maybe BrowseResourcesRequest`.
  - `Yield.delegate`'s stall deadline, and `Xynolog.State.Yield.generate`'s,
    is `Maybe Integer` milliseconds, where it was `Maybe Scientific`.
  - `Auth.me` takes no token: it asks who the client's own token is. A
    session still validates the token it is given, renewing and quarantining
    nothing.
  - `Browse.resourceViewed` is an `STM ()` signal, as every signal is, where
    it was an `IO ()`: each view is reported on the wire once its transaction
    commits, in the order viewed.
- `Xynolog.Registry`'s registry follows what another context writes to its
  storage, as protocol#140 states it (`session/registry-cases.json`,
  `writtenElsewhere`): it holds the knowledge bases storage holds; when the
  active one is removed elsewhere it activates the first left, or none; when
  the active one's sign-in is deleted elsewhere its session ends and it stays
  active with none; and when a sign-in is stored elsewhere for the active one
  while it holds no session, it opens one. Another context's `activeKey`, and
  the sign-ins of knowledge bases not active, change nothing it holds. A
  deletion elsewhere of what is open or last viewed leaves what it holds as it
  is, where it emptied it. It followed only what is open and last viewed.
- **Breaking:** `Registry.kbs` no longer says its entries again when another
  context writes a sign-in: it says them when what it holds changes.
- A decoded value is held to the Required table, as every SDK holds it,
  where the SDK held it to a JSON-Schema validator of its own besides: a
  generated model's `FromJSON` reads its value as the table reads it, so a
  failure whose code no client knows is read without its code, and a type
  stated in place is held by its parent's schema. A union tells its members
  apart by the table's shapes, a gateway URL is held to `HttpEndpoint`'s, and
  a reply's correlation id to `BusFrame`'s. `format` and `uniqueItems`, which
  the table states nothing of, are no longer refused. A refusal says the
  table's fault (`its \`x\` is malformed`).
- The corpus walk reads each payload as the bus reads what it receives:
  through the table (`Xynolog.Internal.Required`), a stamp the channel does
  not declare left out, where it held each to the JSON Schema validator. The
  failure whose code no client knows (`failure-codes.json`,
  `not-invented-yet`) is read without its code, as every SDK's typed reader
  reads it and OCaml's walk holds, where the walk counted it as a
  schema-invalid refusal. Each payload the corpus turns away is listed, and
  must be found.
- **Breaking:** the mark and yield state units' `failure` is
  `StateValue (Maybe DelegationFailure)`, where it was
  `Maybe SomeException`. `Xynolog.Delegation.DelegationFailure` is a job's
  `JobError`, a `BusRequestError` or a `TransportError`.
- **Breaking:** the gather state unit's `error` and `resourceError` are
  `StateValue (Maybe RequestFailure)`, where they were
  `Maybe SomeException`. `Xynolog.Errors.RequestFailure` is a
  `BusRequestError` or a `TransportError`.
- **Breaking:** The types Protocol states in `client/types` are written by
  the one models writer, as every other SDK's, and `Xynolog.Types` exports
  each:
  - `JobEvent c`'s constructors are `JobEventCreated`, `JobEventProgress`,
    `JobEventFailed`, `JobEventRefused` and `JobEventComplete`, and it reads
    and writes its JSON form (`FromJSON`, `ToJSON`). A refused frame is a
    `JobEventRefusedData`, its `channel`, `member` and `reason`, in place of
    the `FrameRefusal`. `Xynolog.Delegation` no longer exports it.
  - `UploadEvent` is removed: `Yield.resource` reports, and
    `Content.putBinary`'s callback takes, Protocol's `UploadProgress`, its
    `UploadProgressStarted`, `UploadProgressProgress` and
    `UploadProgressFinished` each holding its record.
  - `PendingAnnotation` is no longer exported by `Xynolog.State.Mark`.
  - `ReconciledSpan`'s constructors are `ReconciledSpanUniqueMatch`,
    `ReconciledSpanContextRecovered`, `ReconciledSpanFirstOfMany` and
    `ReconciledSpanFuzzyMatch`, each holding its record, built by
    `MkReconciledSpanUniqueMatch` and the like.
- A worker reads a claimed job's params as the schema Protocol's
  `JobCreateCommand` pairs with its job type, by the generated
  `jobTypeParamsSchema`, in place of a schema it named itself.
- Haddock comments carry Protocol's doc text as it reads: each character
  Haddock gives a meaning to is escaped, and a doc of several lines or
  paragraphs keeps them.
- A key credential's grant states its `grant_type` as the generated
  `ClientSecretFormGrantType`, and a client secret's form the word
  `ClientSecretForm.json` states, where both took the word from
  `session/client-assertion-cases.json`.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. A worker's
  claims fail it at once with `job:fail`, as `FailureClassDeterministic`,
  with "the params of a `<jobType>` job are not `<schema>`'s: " and the
  first fault as its error. They send no `job:start`, hand the job to no
  one, and claim again (Protocol's WORKER-CONTRACT R3). A held `yield` job's
  `annotationId` is read once, as the job is claimed; a job whose params did
  not read as `GenerationJobParams` was held, and anchored to none.
- **Breaking:** `CacheState` is generated from Protocol's
  `client/types/CacheState.json` by the one models writer, and
  `Xynolog.Types` exports it, as every other Protocol type; `Xynolog.Cache`
  no longer does. Its constructors are `CacheStatePending`,
  `CacheStateReady` and `CacheStateFailed`. It has no JSON form, and derives
  `Functor` alone: the `SomeException` it fails with has no `Eq`.
- `JobEvent` derives `Functor`, as every report of one type parameter does.
- **Breaking:** `Xynolog.Content.getBinaryStream` and
  `Xynolog.Browse.resourceRepresentationStream` hand their callback the
  generated `ResourceRepresentationStream`, its
  `resourceRepresentationStreamStream` and
  `resourceRepresentationStreamContentType`, in place of the content type and
  the stream as two arguments. `Xynolog.Types` exports it and `ByteStream`,
  the read-once stream (`Stream (Of ByteString) IO ()`) it holds. Neither has
  a JSON form.
- `SearchState` is written by the models' writer, and `Xynolog.Types`
  exports it beside every other model; it reads as well as writes (`FromJSON`
  where its result is) and refuses a member the schema does not state.
  `Xynolog.State.Search` still exports it.
- `Delivered` holds Protocol's Delivered's members: `deliveredPayload`,
  `deliveredCorrelationId`, `deliveredScope`, `deliveredUserId` and
  `deliveredTrace`, each absent when the frame carries none. It held
  `deliveredFrame`, the frame as it came, and `emittedBy`. A reader of the
  frame as it came reads the transport's frames.
- `Delivered` is generated from Protocol's `client/types/Delivered.json`, and
  `Xynolog.Types` exports it beside every other model, as `Xynolog.Bus`
  still does; it reads as well as writes (`FromJSON` where its payload is)
  and refuses a member the schema does not state. Its census is gone.
- `JobEvent`'s type variable is `c`, the type parameter `C` Protocol states
  for a delegation's completion. It was `completion`, a rule of the
  generator's own. What a `JobEvent` holds is unchanged.
- **Breaking:** `Xynolog.Timing` no longer exports the eleven rows a caller
  may set: `busRequestTimeoutMs`, `invalidationWindowMs`, `jobSilenceMs` and
  `jobStatusPollMs` (the client's), and `emitRetry`, `httpRequestTimeoutMs`,
  `streamOpenTimeoutMs`, `reconnectMs`, `lingerMs`, `seenEventIdsCount` and
  `lazyRemoveMs` (the transport's). Their one value is the default record's,
  `protocolClientTiming` or `protocolTransportTiming` of
  `Xynolog.Timing.Settings`, and a caller reads it there. The record is a
  required argument wherever a request it bounds is made, and the library
  builds none of its own: `Client.newClient` takes the `TransportTiming` its
  transport was made with after the client's `ClientTiming`, where it built
  the default record; `Bus.newBus` takes the `ClientTiming` its requests wait;
  and `Worker.newClaims` takes the `ClientTiming` of the bus it makes, which
  `Job.claim` passes from its client. The issuer, service-token, agent,
  discovery and session makers took the caller's record already. `Bus.request`
  takes its deadline as `Maybe Integer`: `Nothing` waits the bus's
  `busRequestTimeoutMs`, as Protocol's `client/surface.json` states for
  `wire.request`, and every namespace of a client asks through the client's
  wire with `Nothing`. `Frame.newFrame` and `Bind.newBind` take no
  `ClientTiming`. No request waited the table's value where a caller's record
  was in scope, so what a request waits is unchanged; the default transport
  record `newClient` held was never read.
- **Breaking:** `Session.signInDevice` and `Session.fromIssuedSession` take
  `KeptSessionOptions`, as `Session.fromKeptSession` does, in place of
  `SessionOptions`, so the session each opens over the sign-in it keeps asks
  the gateway who its token is unless `keptSessionValidate` is `Just False`,
  as Protocol's `client/option-defaults.json` says
  (`keptSignInSessionFromKeptValidate`). This changes what a caller sees: such
  a session asked nobody unless its caller supplied a `sessionValidate`
  callback, and now asks unless told not to; given storage, it keeps for the
  person the gateway names once the sign-in records them. A caller who
  supplied no callback and wants none sets `keptSessionValidate = Just False`.
- **Breaking:** `Session.fromKeptSession` takes `KeptSessionOptions`: the
  session's id, knowledge base, kept sign-in, `keptSessionValidate`, what is
  told when its sign-in ends, and the wall clock. `keptSessionValidate` left
  `Nothing`, the session asks the gateway who its token is, as Protocol's
  `client/option-defaults.json` says (`keptSignInSessionFromKeptValidate`), over
  its own client's `Auth.me`; `Just False` tells it not to. This changes what a
  caller sees: a session `fromKeptSession` opened asked nobody unless its caller
  supplied a `sessionValidate` callback, and now asks unless told not to. The
  HTTP session factory's sessions asked, and still do.
- **Breaking:** `Testing.Client.TestSessionOptions` holds the test's client,
  the session's id, the knowledge base (`testSessionOptionsKb`), the kept
  sign-in, the wall clock, the clock and the timing, in place of a whole
  `SessionOptions`. `testSessionOptionsKb` left `Nothing`, the session is with
  `testingCreateTestSessionKb`, test-kb at `http://localhost:4000`. It takes no
  initial token, renewal, validate callback or sign-in-ended callback: a test
  session renews nothing and asks nobody who its token is.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `inferenceSpecProviders` is a
  `Map InferenceProvider Provider`, and `serviceTelemetryTelemetrySdk` is
  keyed by `ServiceTelemetryTelemetrySpansItemServicesItem`, where each was a
  `KeyMap`. An enumeration a map is keyed by is `Ord`, `FromJSONKey` and
  `ToJSONKey`.
- A frame's refusal is `FrameRefusal` of `Xynolog.Types`, the type of
  Protocol's `client/types/FrameRefusal.json`, where `Xynolog.Transport`
  declared a record of its own; `Xynolog.Bus` and `Xynolog.Transport` export
  it as before. Its fields are `frameRefusalChannel`, `frameRefusalMember`,
  `frameRefusalReason`, `frameRefusalPayload`, `frameRefusalScope` and
  `frameRefusalCorrelationId`, where they were `refusedChannel`,
  `refusedPayload`, `refusedScope`, `refusedCorrelationId` and a `fault`
  that held the member and reason.
- A value's first fault is `Fault` of `Xynolog.Types`, the type of
  Protocol's `client/types/Fault.json`, where `Xynolog.Bus` exported a record
  of its own; `Xynolog.Bus` exports it as before. Its fields are
  `faultMember` and `faultReason`, where they were `member` and `reason`.
- What browsing files, gathering a resource's context and searching for a
  match take for an option left out is generated from Protocol's
  `client/option-defaults.json`. The values are as they were.
- A held job keeps the `HeldJobRecord` its claim handed it, and `jobId`,
  `jobType`, `resourceId`, `params`, `completedUnits`, `unitCursors`,
  `retryCount` and `maxRetries` are read from it through
  `HasHeldJobRecord`, generated from `client/surface.json` and typed as the
  record types them.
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
- A resource's bytes, read whole, are a `ResourceRepresentation`, the type of
  Protocol's `client/types/ResourceRepresentation.json`, where they were
  `Content.BinaryContent`: `Browse.resourceRepresentation` and
  `Content.getBinary` answer one, its bytes its `resourceRepresentationData`
  and its media type its `resourceRepresentationContentType`.
- `Binary`, Protocol's bytes held whole, holds a `ByteString`, where it held
  `Text`; as JSON, which Protocol never sends bytes as, it is their base64.
- `Browse.engines` is a `Cache.Query EnginesWithLimits`, the type of
  Protocol's `client/types/EnginesWithLimits.json`, where it was a list of
  `EngineWithLimits`; `enginesWithLimitsValue` is that list.
- A retry budget is `Xynolog.Types.RetryBudget`, the model of Protocol's
  `client/RetryBudget.json`, where `Xynolog.Timing` declared one of its own:
  its fields are `retryBudgetAttempts`, `retryBudgetInitialDelayMs` and
  `retryBudgetMaxDelayMs`, where they were `retryAttempts`,
  `retryInitialDelayMs` and `retryMaxDelayMs`. One read from JSON is held to
  its schema, so each member is at least 1.
- `ResourceUpload`'s `resourceUploadFile` is a `Binary`, the type of
  Protocol's bytes held whole.
- The HTTP transport names each span and its count by the SDK telemetry
  table, as generated values (`spanContentGet`, `metricXynologBusSent`, …)
  in place of names spelled at each call. What it reports is the same.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- `getAnnotationsResponseMotivation` is a `Maybe Motivation`, where it was a
  `Presence Motivation`. Protocol no longer allows it to be null: a null for
  it is refused as malformed.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- A service health's `kb` is a `KbDid`, the type Protocol states, in place of
  `Text`.
- A value is validated against its schema as Protocol states it: `const`,
  `not`, `propertyNames` and `minProperties` among its keywords, and those of
  a schema that states no `type`.
- A pattern may use the class escapes Protocol's patterns use (`\s`, `\d`,
  `\w`, and outside a class `\S`, `\D`, `\W`), and `\/` and `\:`.
- A union's members are named by what each is, in place of their place in
  the union: the type a member names (`KbEndpointLocalEndpoint`), the value
  its discriminant states, or its title (`ConformanceDriverLineReady`), in
  place of `KbEndpointBranch1` and the like.
- A pending sign-in's issuer is `PendingAuthorizationIssuer`, the type
  Protocol states, in place of `IssuerEndpoints`; `discoverIssuer` and
  `signInWithDeviceGrant` give one. Where each stream was is `LastEventIds`.
- A frame's refusal reason is `FrameRefusalReason`, the type Protocol states,
  in place of `FaultReason` (`FrameRefusalReasonLacks`,
  `FrameRefusalReasonMalformed`).
- `Job.claim` and `Worker.newClaims` take `ClaimOptions`, the type Protocol
  states, in place of `WorkerOptions`; the claims' clock is the client's, and
  `newClaims` takes no timing: each wait the options leave out is the
  protocol's. A filter list that is empty, a stall check that is not positive,
  or a claim, stall or commit timeout that is negative, is
  `InvalidClaimOptions`, in place of `InvalidWorkerTiming`.
- `Job.pollUntilComplete` takes `Maybe JobPollOptions`, the type Protocol
  states, in place of `PollOptions`, and `Maybe` the callback that is told
  each status: either may be left out.
- `Content.putBinary`, `Yield.resource` and `Yield.createFromToken` answer
  `CreateResourceResponse`, the type Protocol states, in place of the new
  resource's id; `Yield.createFromToken` takes `CreateFromTokenOptions`.
- A gateway's URL takes its scheme from the endpoint's `protocol`.
- What each retry rule retries is read from `retryRules`, the value of
  `retry/rules.json`, in place of the SDK's own statuses and methods.
- A type written in place is named as every SDK names it: its owner and its
  member in Pascal case (`AnnotationContext`), a list's item with `Item`
  and a map's value with `Value` after it, in place of the member's
  characters spelled by code point (`AnnotationU40_context`) and `Inline`
  or `AdditionalValue` after it (`AnnotationTargetValue`,
  `BusReplyBoundsRepliesValue`). A union's member written in place is named
  by the union and what the member is (`ConformanceDriverLineAbandoned`, in
  place of `ConformanceDriverLineAbandonedValue`), and as a record or
  newtype is constructed by `Mk` and its name
  (`MkConformanceDriverLineAbandoned`), as the union's constructor for it
  takes that name. A field is named by its record and its member in Pascal
  case (`annotationContext`, `clientSecretFormGrantType`), and an
  enumeration's constructor by its value in Pascal case
  (`AnchorMethodFuzzyMatch`, `SupportedMediaTypeTextXCPlusPlus`,
  `AnchoredTextDeclinedEntryV3`).
- A record drops the members its schema does not name, where it kept them
  in a `…AdditionalProperties` field and wrote them back: only the records
  Protocol states hold other members keep that field (`AgentOrganization`,
  `AgentPerson`, `AgentSoftware`, `JobParams`, `Representation`,
  `ResourceDescriptor`, `ResourceDescriptorIdentifierObject` and
  `ScoredResource`), beside the maps and the objects that name no member
  (`BusFramePayload`). A record built positionally takes no `mempty` for
  them, and a knowledge base is kept as it is read, with nothing to strip.
- A record's fields are in the order its schema states its members, in place
  of the order of their names: `AnchorRect`'s are `anchorRectX`,
  `anchorRectY`, `anchorRectWidth`, `anchorRectHeight`, `anchorRectTop`,
  `anchorRectRight`, `anchorRectBottom` and `anchorRectLeft`. A record built
  or matched positionally binds its arguments in that order, and where two
  fields share a type a positional use still compiles: build and match a
  record by naming its fields.
- A map or a scalar whose schema states nothing its type cannot carry is
  that type, in place of a type that wraps it. `LastEventIds` is a
  `Map ResourceId PersistedEventId`, and `ResourceId` reads and writes as a
  map's key; `ContentFormat` is `Text`. A map written in place is a
  `KM.KeyMap` of its values where it is held (`metadataLabels ::
  Maybe (KM.KeyMap Text)`, `jobMetadataUnitCursors`), in place of a record of
  one `…AdditionalProperties` field (`MetadataLabels`,
  `JobMetadataUnitCursors`). A scalar that states a pattern, a length or a
  range stays a type of its own.
- A union's value is read as the member that admits it, by what each
  member's schema states (its kind, the members an object of it requires and
  allows, the values it and its members may take, and the pattern its text
  matches), in place of trying each member until one parses. Only that
  member is read, and a value it refuses is refused as that member refuses
  it, where it was refused as the last member tried refused it.
- What a caller leaves out of these options is not sent, and the service's
  own default applies (protocol#109): `Browse.resources` and
  `Match.resources` no longer send a `limit` of 100 and an `offset` of 0,
  `Gather.annotation` no longer sends a `contextWindow` of 2000, nor an
  `options` member when it is given none, and `Match.search` no longer sends
  `useSemanticScoring` true. Its `limit` is still 10 when none is stated.
- `stateDirectory` takes Protocol's `System` (`SystemMacos`, `SystemWindows`,
  `SystemOther`), and `thisSystem` is one, where each was the system's name as
  `Text`.
- What discovery reads is the generated types Protocol names, in place of
  `Xynolog.Discovery`'s own: `parseDiscoveryDocument` gives a
  `Xynolog.Types.DiscoveryState` (`DiscoveryStateDiscoveryAbsent` of a
  `DiscoveryAbsent`, its reason and diagnostic, or
  `DiscoveryStateDiscoveryManaged` of a `DiscoveryManaged`), `readDiscovery`
  a `DiscoveryRead` (either of those, or `DiscoveryReadDiscoveryUnchanged`),
  and `discoveryDiff` and `subscribeDiscovery` a `DiscoveryDiff`, whose
  fields are `discoveryDiffState`, `discoveryDiffAdded`,
  `discoveryDiffUpdated`, `discoveryDiffRemoved` and
  `discoveryDiffDuplicated`. `Xynolog.Discovery` no longer exports
  `DiscoveryState`, `DiscoveryRead` or `DiscoveryDiff`, nor `Absent`,
  `Managed`, `Read` and `Unchanged`.
- `SignIn`'s `signInToken` and `StoredSession`'s `storedSessionAccess` are
  an `AccessToken` (protocol#124), in place of `Text`: one is built
  `AccessToken token`, and read with `accessTokenValue`.
- `UploadStarted` and `UploadProgress`'s total, and
  `ConformanceDriverLineProgressProgress`'s
  `conformanceDriverLineProgressProgressTotalBytes`, are a `Maybe Integer`:
  an upload states its total only when its source states its length
  (protocol#121), where an unsized source reported a total of 0.

- Only what the protocol lets a caller override can be set, and by the record
  of its home. `Client.newClient`, `Frame.newFrame`, `Bind.newBind` and
  `Job.newJob` take a `ClientTiming`; `HttpOptions`' `httpTiming`,
  `IssuerOptions`' `issuerTiming`, `Http.Discovery.httpDiscovery`,
  `Session.newSession` and `TestSessionOptions`' `testSessionOptionsTiming` take
  a `TransportTiming`.
- What makes a client over HTTP takes the client's `ClientTiming` after its
  `HttpOptions`: `Client.fromHttp`, `Session.fromHttp`,
  `Session.fromIssuedSession`, `Session.fromKeptSession`,
  `Session.signInDevice`, `Session.signInAgent`,
  `Registry.newHttpSessionFactory` and
  `Registry.Identity.describeConnection`. `XynologBrowserConfig` states it as
  `registryClientTiming`, and `Testing.Sessions.newScriptedSessions` takes both
  records.
- `Xynolog.Timing.Settings.withOverrides` applies a JSON object to the record it
  is given, and refuses a name that record does not hold.
- `Tokens.renewalDelay`, `Tokens.refreshDelay`,
  `Delegation.deriveStallDeadlineMs` and `State.Mark.newMarkStateUnit` take no
  timing: what they read is fixed.
- A persisted cache value is held to the Required table as every SDK holds
  it before it is decoded, and what is decoded is the value as the table reads
  it: a stored `ResourceDescriptor` whose `description` is null, which its
  schema allows only as a text, is an entry the cache never kept, as is a list
  with an item of the wrong kind.
- **Breaking:** `StoragePersister.newStoragePersister` takes a `Held` value
  type, a shape of the protocol, and a persister of any other value type does
  not compile, as in Rust: every type generated from a component schema, an
  id among them, is `Held` as that schema, a list as an array of its item's
  shape, and `Text`, `Bool`, `Int`, `Integer`, `Double` and `Scientific` as
  only that kind. `Xynolog.StoragePersister` exports the class.
- **Breaking:** `ContentFormat` and `LastEventIds` are newtypes
  (`ContentFormat {contentFormatValue :: Text}`,
  `LastEventIds {lastEventIdsValue :: Map ResourceId PersistedEventId}`), no
  longer synonyms of what they hold, as every other component schema whose
  value is a text, a number, a list or a map already is. Each is `Held` as its
  own schema: a persister of `LastEventIds` holds each stored value to it, a
  key that is no resource's id a fault.
- Protocol is pinned at protocol#134:
  - `Xynolog.Types.RequestFailureCode` (a `BusRequestCode` or a
    `TransportCode`) is why a request failed, and `DelegationFailureCode`
    (one of those, or a `JobCode`) is why a delegated job's follower ended
    without its result. Each has a constructor per vocabulary, which converts
    that vocabulary's code to it (`RequestFailureCodeBusRequest`, …), reads
    and writes as the code's text, and has the vocabularies' functions
    (`requestFailureCode`, `parseRequestFailureCode`).
    `Xynolog.Errors.requestFailureOf` and `Xynolog.Delegation.delegationFailureOf`
    read them from an exception. Each error keeps its own vocabulary's code.
  - `RetryRules` requires `follow`, the table's rule that a follower's failed
    ask for its job's status is asked about.
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at its next `jobStatusPollMs` only when the `follow` rule names the code
    (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`, `unavailable`).
    Any other failure ends `Mark.delegate` and `Yield.delegate` with that
    `BusRequestError` or `TransportError`, and the job is not cancelled. It
    used to ask again after any bus or transport failure.
  - **Breaking:** `Retry.RetryRule` has `Follow`, and `Retry.retryable`
    takes the code a request failed with, a `Maybe RequestFailureCode`, after
    whether it is keyed.
  - **Breaking:** `Registry.setActiveKb` and `Registry.signIn` refuse an id
    the registry holds no entry of with `Xynolog.Errors.UnknownKbError`, which
    names it (`unknownKbErrorKbId`) and has no code, and change nothing the
    registry holds or keeps. `setActiveKb` used to store the id as the active
    one and build no session, and `signIn` kept tokens for it.
  - **Breaking:** `BrowseFilesResponse` is gone, as it is from Protocol.
    `Browse.files` gives `BrowseDirectoryResultResponse`, which Protocol now
    closes.
  - **Breaking:** `BrowsePanelOpenEvent` carries an optional
    `browsePanelOpenEventAnchorRect`, so a record built of it states one.
  - **Breaking:** `ReplayableBody` and `bytesBody` are gone.
    `Xynolog.Types.ByteSource`, generated from Protocol's
    `client/types/ByteSource.json`, is what `Content.putBinary` takes, and
    `Yield.resource` takes it as the `putBinaryRequestFile` of a
    `PutBinaryRequest`: `byteSourceLength`, when it is known, and
    `byteSourceOpen`, which opens the bytes afresh. `Content.byteSourceOf`
    makes one of whole bytes. A source that states no length is sent chunked,
    with no `Content-Length`; its progress states no total and reaches every
    byte by the time the upload resolves. Every sending opens the source
    again, a retry after an unanswered send among them. The conformance driver
    runs `upload-unsized`.
  - **Breaking:** a source that fails ends its upload with a `TransportError`
    of code `error`, not retried, whose message begins `Upload source failed:`
    and carries the source's own error: one that cannot be opened, whose read
    fails, or that gives more or fewer bytes than the length it states. A
    length that differs was `bad-request`. A failure of the network stays
    retried once, then `unavailable`. A source whose release fails never
    changes the upload's outcome: the failure is reported on
    `Transport.errors` as `error`, and the upload resolves as the gateway
    answered, or with the failure that ended its sending.
  - An empty source reports `UploadProgress` of 0 after `UploadStarted`, and an
    upload's `content.put` span states `content.size_bytes` only when its
    source states a length.
- Protocol is pinned at protocol#136:
  - **Breaking:** `ByteSource` is now one of two kinds. `Held FilePath` is a
    file the host holds. `Produced` is the bytes a caller opens, with today's
    `byteSourceLength` and `byteSourceOpen`, so a source built with the
    `ByteSource` constructor is built with `Produced`. Those two name its
    fields only where a source is built or matched: neither is a function,
    which would fail on a held one. `Content.byteSourceOf` still makes a
    produced one. The SDK opens a held file for each sending, before the
    sending is made, and closes it however the sending ends. Its length is the
    size of the file it opened as the upload begins, so a file that then grows
    or shrinks fails as a length mismatch. A file that cannot be opened or read
    fails the upload as a `TransportError` of code `error`, its cause kept, and
    is not sent again.
  - An upload's `content.put` span learns the source's size inside the span.
    A held file that cannot be opened has no size: its upload reports
    `UploadStarted` with no total, in a span with no `content.size_bytes`,
    then fails.
- Protocol is pinned at protocol#137:
  - The bytes constructor is `Content.byteSourceOf`, the name Protocol's
    surface gives it in every SDK. It makes a produced source that states
    the bytes' length. No release had another name for it.
  - A held file's length is the size it has when its upload begins, which
    `UploadStarted` and every `UploadProgress` state. A sending that finds
    the file another size, a resend after an unanswered send among them,
    fails the upload as a `TransportError` of code `error`, reported on
    `Transport.errors`, whose message begins `Upload source failed:` and
    names both sizes, and the file is not sent again. No release sent a
    held file otherwise.
  - **Breaking:** `Registry.signOut` and `Registry.removeKb` refuse an id the
    registry holds no entry of and no sign-in is stored for with
    `Xynolog.Errors.UnknownKbError`, which names it, and change nothing the
    registry holds or keeps, as `setActiveKb` does. A sign-in stored for an id
    with no entry, as another context's removal can leave one, is forgotten
    and revoked as any is. Both used to accept any id.
  - The conformance driver runs `upload-held`, which writes its bytes to a
    file of its own directory and uploads it as `Held`, and `resize-held`,
    which puts other bytes in its place.
- A test cancels an upload while its connection is stalled, the gateway
  having read the request's head and 64 KiB of a 32 MiB body and nothing
  more, and holds that the upload releases its source's opening within 5 s
  while the gateway still holds the connection.
- The open-resource cases read the requests they made once every check the
  case expects has asked. They read them once the runtime settled, which a
  check blocked on a timer on its way to its ask passed.
- The test of an upload cancelled while its connection is stalled waits on
  the peer's stall, not on its source going quiet, and holds no bound on
  what the source gave: how much the HTTP stack takes before it blocks is
  the host's. The HTTP peer cuts or stalls only an upload over the length a
  case sets (`faultedUploadsOver`). An upload an earlier case abandoned
  could reach the peer after a later case set a cut, and take it: on a
  starved host the cut upload was sent whole on its retry.

- **Breaking:** `Xynolog.Worker.trace` gives a `TraceCarrier`, where it gave
  a `Maybe TraceCarrier`: a job whose claim's reply carried no trace has one
  begun afresh where the reply is read, and the failure the worker sends for
  params that are not its job type's, and a stop's, are sent in it
  (WORKER-CONTRACT T1, protocol#138). It is the trace of the reply's
  receipt, the `bus.recv:job:claimed` span begun with no parent through the
  installed OpenTelemetry tracer, whose sampler decides whether it is
  sampled. When no tracer records that span, as when none is installed, its
  ids are drawn from a cryptographic source and it is written unsampled
  (`-00`): nothing may have recorded it. It is never the trace of whatever
  span is active.
- A frame received over HTTP that carries no trace is received in a
  `bus.recv:{channel}` span with no parent, where it was a child of whatever
  span the receiving thread had active. The trace a frame carries is read as
  W3C Trace Context states it, as the wire carries it, where it was read by
  the installed propagator.
- **Breaking:** A count is an `Integer`, where it was a `Scientific`
  (protocol#144): `ListResourcesResponse`'s `total`, `offset` and `limit`;
  the `total` of `GetAnnotationsResponse`, `GetAnnotationHistoryResponse` and
  `GetEventsResponse`; `GenerationJobParams`' and `GenerationJobRequest`'s
  `maxTokens`; and `InferenceLimits`' `contextTokens` and `maxOutputTokens`.
  Each is read only as a whole number within its bounds (a `limit` of at
  least 1), and is written as an integer. `Delegation.deriveStallDeadlineMs`
  takes `maxTokens` as a `Maybe Integer` and gives an `Integer`.
- **Breaking:** `Xynolog.Gateway.GatewayOperations` has `getCurrentUserOnce`,
  which asks who a token is once, as an agent's naming request is
  (TRANSPORT-HTTP § An agent's sign-in), beside `getCurrentUser`. A
  `getCurrentUser` that carries a token of the caller's, the ask a session
  validates its token by, is a read: one that got no answer, its connection
  failed or closed before any response, is sent once more after
  `requestRetryPauseMs` (`session/cases.json`'s `startup`, protocol#138). Any
  status, a 503 among them, is the gateway's answer, and the ask is never sent
  again for it: the transport rule's status retries are not the ask's.
- `Xynolog.Registry.removeKb` revokes the sign-in it forgets at its issuer, as
  `signOut` does: in the background and as a best effort, at the sign-in's
  revocation endpoint where it names one (protocol#138).
- `spanBusRecv`'s documentation states the trace a frame sent under no trace
  is delivered in, as Protocol does (protocol#149): its `bus.recv:{channel}`
  span's, a root, when the installed OpenTelemetry tracer records that span,
  and none when no tracer is installed or the sampler drops it. The SDK
  already delivered it so, on `Client.wire` and on the client's own bus
  alike; tests now hold it with no tracer installed and on the bridged bus.
- **Breaking:** every JSON text the SDK writes lays out its numbers as its
  JSON bodies do (protocol#153), where aeson's `encode` laid them out: a
  kept cache document, a stored session, the kept knowledge bases, a pending
  authorization, the sign-in store's file, the bus log's payload, and
  `Testing.Transport`'s `retryKey`. Each takes the new forms the entry for a
  `number` member above lists: `1e-7` where it was `1.0e-7`, `0.05` where it
  was `5.0e-2`, `1e+21` where it was `1000000000000000000000`, and
  `12345678.5` where it was `1.23456785e7`. A value carried without being read
  is written as the double nearest it, as the entry above says. The writer is
  public as
  `Xynolog.WireJson.wireJson`, a new module, and the conformance drivers
  write each line with it.
- **Breaking:** a kept cache's value is no longer a `Double`: `Held` has no
  `Double` instance, so `newStoragePersister` for one does not compile. A
  kept number is a `Scientific`, as every generated `number` member is, and
  so a NaN or an infinity, which RFC 8785 says no JSON writer may write
  (protocol#153), can no longer be kept. aeson's `ToJSON Double` wrote one
  quietly into the kept cache document, where the other SDKs refuse it. A
  value put into a kept cache by `Cache.set` or `Cache.patch` now never
  holds a NaN or an infinity, so neither call can be refused for one.
- **Breaking:** a number past the greatest double, as `1e400`, is refused in
  the caller's own call, as a NaN or an infinity is (protocol#155), where it
  was written as `1e+400`: the double nearest it is infinite, which has no
  JSON text. `Xynolog.WireJson.wireJson` is
  `ToJSON value => value -> Either Text Lazy.ByteString`, where it answered
  the text alone, and answers `Left "1e+400 is no JSON number"` for a value
  holding one, as a `number` member a caller builds or as a member a payload
  carries. Nothing is sent, published or kept. An emit, a request, a report
  or a signal, local or on the wire, and an upload whose form part holds one,
  fail with `TransportError` coded `error` naming the number, as an emit of a
  payload that is not its channel's does. A stored value, the kept cache's
  document, the resumption places, the registry's documents, a pending
  sign-in and the sign-in store's `tokens.json` refuse their write with the
  `IOError` the registry and the sign-in store fail a write they cannot make
  with; a kept cache's save so refused is owed, as any refused save is. A
  number read past the greatest double is read as before, held as read: a
  stored document holding one still loads, and a cache key holding one is
  still a key. A text holding one whose exponent no `Int` holds, as
  `1e9223372036854775808`, is no JSON off the stream, as aeson 2.3.3.0 reads
  it.

### Removed

- **Breaking:** `ContentTransport`'s operations take no token of the caller's.
  Each content read and upload carries the transport's token, renewed and
  quarantined as any request's, as in the other eight SDKs and as
  TRANSPORT-CONTRACT § Content and the gateway's own operations says. It was
  `Content.getBinary contents (Just token) resource`; it is
  `Content.getBinary contents resource`, and so for `putBinary`,
  `getBinaryStream`, `getResourceGraph`, `getAnnotations` and
  `getAnchoredText`.
- **Breaking:** `Xynolog.Types` no longer exports `EmitOnBusHeader0` or
  `UploadResourceHeader0`, which nothing constructed: a route holds a
  required header to its schema by name. The Archivist's
  `ArchivistStoreResourceHeader0` and `ArchivistStoreResourceHeader2` are
  gone with them.
- `Xynolog.Timing.Settings` no longer exports `Settings` or `protocolSettings`.
  A fixed timing is read from `Xynolog.Timing`, and cannot be set.
- `CacheOptions` has no `cacheSaveDebounceMs`: a cache waits the protocol's
  `saveDebounceMs` before it saves.
- `StoragePersister` has no `persisterMaxBytes`: a document larger than the
  protocol's `maxStoredBytesCount` loses the entries received longest ago,
  until it fits.
- `Session.signInAgent` takes no `RetryBudget`, and signs the agent in once,
  as every SDK does: a failure is thrown as it came, and starting the sign-in
  again is the service's, on its own backoff (Protocol's WORKER-SERVICE R3).
  It was `signInAgent http options budget service`; it is
  `signInAgent http timing options service`.
- `Xynolog.Types.Presence` is removed. No member of Protocol is both optional
  and nullable, so a model's optional field is a `Maybe`.
- `Xynolog.Discovery.Reasons` is removed, and `Xynolog.Discovery` no longer
  exports it: an absent launcher's reason is
  `Xynolog.Types.DiscoveryAbsentReason`, the type Protocol states
  (protocol#124), whose constructors are
  `DiscoveryAbsentReasonNotFound`, `DiscoveryAbsentReasonNotJson`,
  `DiscoveryAbsentReasonInvalid`, `DiscoveryAbsentReasonUnsupportedVersion`
  and `DiscoveryAbsentReasonUnreadable`, and whose word is
  `discoveryAbsentReasonText`, in place of `DiscoveryAbsentCode`,
  `DiscoveryAbsentNotFound`, …, `discoveryAbsentCode` and
  `parseDiscoveryAbsentCode`.
- The SDK no longer carries a JSON Schema of every Protocol type, nor a
  JSON-Schema validator of its own beside the Required table: it holds a
  value to the table alone. `Testing.Transport` reads
  what a reply states beside its response from `operationReplyNames`, where it
  read the reply's schema. A route's required headers are named alone, where
  each named the schema only that validator held. The SDK no longer depends
  on `regex-tdfa`.

### Fixed

- Protocol 716b8d1 (protocol#170): every read of JSON text the SDK receives
  or keeps (a stream's line, an HTTP answer, a token's claims, a stored
  value, the kept cache's document, the resumption places, the registry's
  documents, a pending sign-in and the sign-in store's `tokens.json`)
  decides each number by its whole text before aeson reads it, its exponent
  never narrowed. A number that rounds below
  the least positive double is 0, whatever its exponent
  (`1e-9223372036854775809`, `0e9223372036854775808`). The stream refuses a
  frame holding a number past the greatest double whose exponent no 64-bit
  integer holds (`1e9223372036854775808`, `1e18446744073709551617`),
  `FrameRefusalReasonMalformed` at the member that holds it and with no
  payload, where aeson 2.3.2.0 wrapped the exponent and the frame was
  delivered holding 0, 1 or 10; and it delivers a frame holding
  `1e-9223372036854775809` as 0, where it refused it. The SDK takes aeson
  2.3.3.0, which refuses an exponent no `Int` holds where 2.3.2.0 wrapped
  it.
- Protocol 716b8d1 (protocol#170): `Xynolog.Tokens.tokenExpiry` gives no
  expiry for a token whose `exp` is past the greatest double (`1e400`),
  where it gave that number and the token never expired; `refreshDelay`
  schedules nothing for it, and the sign-in store writes no `expiresAt`.
- `Xynolog.Testing.Transport`'s `FaultyTransport` marks each frame's arrival
  as the HTTP transport does (`bus.recv:{channel}`, in the trace it was sent
  under), and delivers it in that trace or, sent under none, in the one its
  arrival began when the installed tracer records it. A reply is sent under
  none, so a job held over the double is in its reply's arrival's trace, and
  a parent-based sampler records what is done for it. It was delivered in no
  trace, and the job held in an unsampled one of its own. A frame a test
  `deliver`s is delivered in its `frameTrace`, where it was delivered in none.
- A job a worker holds when `Xynolog.Worker.stop` stops it is failed in the
  job's own trace, the one its claim's reply arrived in (WORKER-CONTRACT
  T1), where it was failed in none. A job a claim is answered with as the
  worker stops is failed in its own trace too.
- An event that carries an annotation a resource's annotation list lacks adds
  it at the list's end and grows the list's `total` by one, where the total
  stayed what the gateway answered (`client/refresh.json`, protocol#138).

## 0.8.1

### Added

- Builds with GHC 9.12 as well as 9.10 (`base < 4.22`, `time < 1.15`), as
  `tested-with` states.
- Hackage shows the package's homepage, bug tracker, source repository and
  this changelog.
- The README is Hackage's page for the package: it says what the SDK is, how
  to add it to `build-depends` and take releases up to the next minor, and
  then shows a first program, which connects and reads the knowledge base's
  name, before signing in and the eight verbs. How the SDK itself is built
  and checked moves to CONTRIBUTING.md, which the README's last line links to.
- The README links to the repository's files at the release's tag, so its
  links resolve on Hackage and show the files as of the release.

### Changed

- The README's coverage badge reads the package: `make test-haskell` writes
  the suite's coverage, less Cabal's generated `Paths_xynolog`, and CI
  uploads it to Codecov.
