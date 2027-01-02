# Changelog

The changes to the Xynolog SDK for C#, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Representation`, its `Checksum` is `required`, and never null.
- **Breaking:** `ServiceTables.ArchivistLayout` states every kind of file there
  is in a knowledge base's folder, as `Files`: where it is, how it is written,
  the schema it keeps to, and who writes it (protocol#343). Its project file
  and the files that had a table of their own, `ChosenFiles`, are among them. A
  log's place is its `Directory`, where it was its `Path`, and `StackDirectory`
  is where the stack's documents are. What the Archivist makes again from the
  record is a table of its own, `ServiceTables.ArchivistDerived`.
- **Breaking:** of the functions of `ServiceTexts`,
  `ArchivistLayoutFilesInferencePath` takes the place of
  `ArchivistLayoutStackInference`, `ArchivistLayoutStreamsResourceDirectory`
  that of `ArchivistLayoutStreamsResourcePath`, and so of a principal's and a
  conversation's, `ArchivistLayoutFilesAnchoredTextPath` that of
  `ArchivistLayoutChosenFilesAnchoredTextPath`, and so of a message's and a
  given text's, `ArchivistDerivedFilesViewPath` that of
  `ArchivistLayoutViewPath`, and `ArchivistDerivedFilesStorageUriPath` that of
  `ArchivistLayoutStorageUriIndexPath`.
  `ArchivistLayoutFilesResourceEventsPath` and three more give the place of a
  file of events.
- **Breaking:** what a word of the Steward's rules means is stated with the
  rules (protocol#351). `ServiceTables.StewardRules` has `Definitions`: each
  word that is defined, and each way for it to be so.
  `ServiceTables.StewardWords` has `Facts`, the words that need code of their
  own, where it had `Predicates`. A part of a rule is a `StewardRulePart`,
  whose word is any there is.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `MayStillRun` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun. A request of an exclusive `ControlMethod`
  waits for its turn, and holds the other exclusive requests off while it has
  it. One that has given its turn up goes on beside the next.

## 0.8.5

### Added

- `Xynolog.Types.ResourceOrigin`: the address a resource came from (`Address`,
  an absolute URI) and how that address was learned (`Learned`, the new
  `Xynolog.Types.OriginLearned`: `Given`, `Read` or `Stated`). An upload states
  one as `PutBinaryRequest.OriginatedFrom`, and its form carries it as JSON
  text in the field `originatedFrom`. One that states none sends no such field
  (Protocol c307272, protocol#267).
- The sdk conformance driver's `put` takes `originatedFrom`, an object, for
  Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `Job.CreateAsync` asks for a job, a `JobDescription`, and answers with the
  job, which its caller need not follow. `Job.TakeAsync` takes one that waits,
  and `Job.CompleteAsync` and `Job.ReleaseAsync` end the attempt of whoever
  holds it. Each is answered with whether it was `Accepted` and the `Job` as it
  stands, so somebody who comes too late is told who has it, and nothing fails.
- `Job.WorkersAsync`: the accounts whose programs take jobs, and what each of
  their workers accepts. `Browse.ProfilesAsync`: everybody a knowledge base
  knows by name, or those of some DIDs, for whoever is to ask somebody by name.
- `Mark.Delegate`, `Yield.Delegate` and `Yield.DelegateAnchoredText` take
  `askedOf`, whom the job is asked of, null for anybody.
- `Worker`: one of the things a program runs that take jobs, with the id it was
  made with, what it `Accepts`, and its `Engine` and `Limits` where it has them.
  A program makes each once, when it starts, and gives it to `Job.Claim` of
  whatever client it has. So the job in hand, and an end that was not answered,
  outlive a client that is replaced. A client tells the queue which workers it
  runs before any of them claims, and again when that changes, and ends what a
  killed run of the program left.
- A held job is given back with `ReleaseAsync`, with the units it reached: it
  waits for somebody again, and no try is spent.
- `IHeldJob` is `IDisposable`: a job that has no end when it is disposed of is
  failed, so its worker goes on to the next.
- What was made for a job, by the record and by nobody's word: the `Made` of a
  `Job` that ended, a `JobMade`, which counts the annotations or names the
  resource or the text.
- `Xynolog.Jobs.JobDescriptions.JobDescription`: what a job asks for, read from
  the job, as a `JobRequest`.
- A resource's scope carries the recorded cancellation of a job,
  `job:cancelled`, whose event is a `JobCancelledPayload` (protocol#273), and
  that a job was given back, `job:released`, whose event is a
  `JobReleasedPayload` (protocol#328).
- `Xynolog.State.JobsStateUnit`: every job of a knowledge base, or of one of its
  resources, as one `JobsState` a program reads and watches: this client's own
  and everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each
  change as the dispatcher announces it.
- `Job.ListAsync`: one page of the jobs a knowledge base's queue has, or of one
  resource's, oldest first, the ended among them (protocol#274 and
  protocol#290). Its `JobListRequest` states a `Limit`, 1 to 200, and the place
  the page begins `After`: the `Next` of the page before. A page with no `Next`
  is the last.
- `Job.Announce`: every `job:announce`, a job as the queue has it after a
  change, or the id of one the queue has let go of (protocol#290).
- A job's `Metadata` has a `Revision`, which each change of the job raises, and
  the `Params` of a job of one annotation name it, as `AnnotationId`
  (protocol#290).
- Who asked for a stop, and when: the `CancelRequested` of a `JobRunning` and of
  a job that ended after it was asked for, a `JobStopRequested` (protocol#273,
  protocol#276 and protocol#328).
- `SpecificResource` has a `Selector`: the passage of its source it names, as a
  generation's citation states it (protocol#271).
- `Xynolog.Services.ServiceTables.WorkerGenerationChoices`: the tasks and the
  structures a generation can be asked for, each with the label a client offers
  it by (protocol#272).
- `Yield.Representation`: adds a file to a resource, beside its display, such as
  the drawing a picture was made from (protocol#277). It is an upload, as
  `Yield.Resource` is, and gives, awaited, an `AddRepresentationResponse`: the
  representation as the resource holds it. It takes a
  `PutRepresentationRequest`, whose `Rel` is an `AddedRepresentationRole`:
  `Source`, `Thumbnail`, `Preview`, `Optimized` or `Other`.
  `HttpContentTransport.PutRepresentationAsync` sends it.
- `PutBinaryRequest.Representations`: a resource's further files, sent with it in
  one upload. The upload reports the bytes of all its files as one count, with a
  total only where every one of its sources states a length.
- `Browse.ResourceRepresentationAsync` and
  `Browse.ResourceRepresentationStreamAsync`, and
  `HttpContentTransport.GetBinaryAsync` and `GetBinaryStreamAsync`, take a
  `checksum`: the bytes of the resource's representation that has it, where they
  give the display's without one. A gateway from before protocol#277 answers a
  read by checksum with the display's bytes.
- `Xynolog.Resources.ResourceReaders`: `PrimaryRepresentation`, a resource's
  display, wherever its description lists it, and `PrimaryMediaType`, the
  display's media type. Each is null for a resource with none. They were
  internal.
- `SupportedMediaType.ApplicationVndAppleDrawing`: the media type
  `application/vnd.apple.drawing`, which Xynolog stores.
- The sdk conformance driver's `put` and its uploads take `representations`, the
  resource's further files, for Protocol's
  `sdk/wire/content-upload-representations` and
  `sdk/wire/upload-representations-progress`.
- `ServiceStatus` has a `Container`, a `ServiceContainer`: the container a
  service runs in, by its name, the image it was started from, the most memory
  it may use and when it was started (protocol#281).
- `ServiceTexts` gains a function for each answer the Archivist gives a file
  added to a resource, such as `ArchivistMessagesHttpRepresentationPlaceTaken`,
  and for its refusal of new content sent to another place than the display's
  (protocol#277).
- `Xynolog.Types.Instrument` (protocol#279): one thing an act was done with,
  such as a model, a text extractor, an application or a pen. It has a `Name`,
  and may have a `Provider`, a `Version` and `Settings`: numbers, texts, and
  true or false, each an `InstrumentSettingsValue`, under names of the writer's
  choosing. It is the caller's own word, which the knowledge base records beside
  who acted, and never checks. An `Annotation`, a `ResourceDescriptor` and a
  `Representation` have the `Instrument` of the act that made them, and a
  `StoredEventResponse` its own.
- The calls that record something take an `instrument`, optional, and last but
  for the cancellation token: `Frame.AddEntityTypeAsync`,
  `Frame.AddEntityTypesAsync`, `Frame.AddTagSchemaAsync`,
  `Mark.AnnotationAsync`, `Mark.DeleteAsync`, `Mark.ArchiveAsync`,
  `Mark.UnarchiveAsync`, `Mark.UpdateEntityTypesAsync` and `Bind.BodyAsync`, and
  a held job's `CommitAsync`, `CompleteAsync`, `FailAsync` and `ReleaseAsync`. An
  upload states one as `PutBinaryRequest.Instrument`, each further file its own
  as `PutRepresentationRequest.Instrument`, and a clone as
  `CreateFromTokenOptions.Instrument`. Each call says its own, and none is kept
  for the next. An end the SDK says of itself carries none.
- The sdk conformance driver's `put` and its uploads take an `instrument`, and
  so does each of their `representations`. The worker conformance driver's
  `commit`, `complete`, `fail` and `release` take one.
- The bus registry states which commands may say what they were done with
  (protocol#279): `Xynolog.Protocol.BusRegistryTable` gains `Instrument`.
- `MediaTypes`, which was internal. `MediaTypes.CloneFormat` is the format a
  clone is stored in, by its source's media type, and
  `MediaTypes.StorageFileName` a file name made from a title in a format, or
  null for a format the registry has no row for. They are for a program that
  proposes a place, as `Yield.CreateFromTokenAsync` asks for one.
- `PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind of
  id of its own, with `Parse` and `TryParse`.
- `ArchivistStreamName` (protocol#296): what a log of a knowledge base's record
  is called: `resources/` and a resource's id, `vocabulary`, or `principals/`
  and the DID of a person or an agent. The Archivist's routes gain those that
  read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `ServiceTexts` gains a function for the Archivist's refusal to start over an
  event file that is in no log, `ArchivistMessagesBootMisplacedEvents`, and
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
  `ArchivistMessagesLoggedDirectoryNotFlushedFieldsDirectory` (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `Yield.Message` uploads one as a turn, `Yield.TurnAsync` makes a
  resource the knowledge base has a turn, and `Mark.NameConversationAsync` names
  the conversation. Their ids are kinds of their own, `ConversationId`,
  `TurnId`, `RunId` and `CallId`, and the caller makes them.
- `client.Conversation`, an `IConversationNamespace`: what is recorded of a
  model run over a conversation (protocol#303). `StartRunAsync` says what the
  model is given and shown, `CallToolsAsync` each tool it calls, with its
  arguments, a `ToolArguments` of any JSON, `ReturnToolAsync` what came of one,
  and `EndRunAsync` that the run ended with no answer. `Yield.GivenText` keeps a
  text a model is given, its instructions or the definitions of its tools: the
  same text is one resource.
- `Browse.Conversations`, `Browse.Conversation` and `Browse.ConversationRun`:
  live queries of the conversations a knowledge base has, of one, as a
  `Xynolog.Types.Conversation`, and of one run over it, as a
  `ConversationRunDetail` (protocol#303). A turn that is added asks again for
  all three, a name for the first two, and a run that starts or ends for the
  last two.
- `HttpContentTransport` has `PutMessageAsync`, `PutGivenTextAsync`,
  `GetConversationAsync` and `GetConversationRunAsync`, which send and read them
  (protocol#303).
- `ResourceDescriptor` and `ResourceCreatedPayload` have `MadeAs`, which says
  that a resource was made as a message, as instructions or as tool definitions,
  and `BrowseResourcesRequest` takes `MadeForConversation`, which admits those
  alone, or none of them (protocol#303).
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `GatewayMediaTokenClaims` has the `Checksum` of the file a media token opens,
  a new enum, `GatewayMediaTokenClaimsChecksum`, and `ServiceTexts` gains a
  function for it, also `GatewayMediaTokenClaimsChecksum` (protocol#314).
- `BusChannels.ChannelFacts`: every channel's `ChannelFacts`, by its name. A
  channel's facts are what its payload is (`Shape`, a `ChannelShape`), the
  schema a payload emitted on it is validated against (`Validate`), its `Kind`,
  `Audience` and `Effect`, whether it never crosses the wire (`InProcess`), who
  may emit it (`MayEmit`), whether its emitter may say what they did it with
  (`Instrument`), how it is delivered (`Delivery`), and the stamps its payload's
  schema declares (`Stamps`). An event of the record's `Shape`, a
  `ChannelShape.StoredEvent`, gives its `RecordStream`: what the stream it is in
  is of (`Kind`), and the member of the event that says which one (`NamedBy`).
  What is absent is null.
- `BusChannels.MarkCommit`, `BusChannels.WeaveApplied` and
  `BusChannels.BusResumeGap` say what the bus registry says of them.
- `Yield.AnchoredText`, and `HttpContentTransport`'s `PutAnchoredTextAsync`: the
  text of a file whose bytes are not its text, such as a PDF, with the place of
  each word, added as one of its resource's files (protocol#307). A
  `PutAnchoredTextRequest` says which bytes it was read from, as
  `ContentChecksum`, and, where those have a text already, which one it
  `Replaces`. A `Representation` has a `ContentChecksum`, which says of an
  anchored text what it was read from.
- `Yield.DelegateAnchoredText`: asks a worker to read a file for its text, and
  follows the job (protocol#308). Its result, an `AnchoredTextJobDone`, says what
  became of the text.
- `Xynolog.Resources.AnchoredTexts.UnpackAnchoredText`: the text and the place of
  each word that such a file holds, or the decline that says why there is none.
- `AnnotationTools.TextUnder`: the text under a rectangle on a page, for the quote
  of an annotation drawn there. It refuses a text with an item outside it, as
  `AnnotationOfSpan` does.
- `AnnotationTools.PdfFragment` and `AnnotationTools.PdfRectangle`: the
  `FragmentSelector` that holds a rectangle on a page of a PDF, and the rectangle
  one holds, or null (protocol#329). A rectangle that no reader would find is
  refused with an `ArgumentException`.
- `BusOperations.JobAsk`, by which a service has the queue hold a job that a rule
  asks for, and `JobRule`, the rule: a job's `Metadata` and the events of its
  attempts name it where nobody asked for the job (protocol#311). `ServiceTables`
  gains what the service that asks goes by: `StewardFollowed`, `StewardRules` and
  `StewardWords`.
- `ServiceTexts` gains a function for each refusal of an anchored text, such as
  `ArchivistMessagesHttpRepresentationTextReplaced`, and for what a worker says of
  a file it reads.
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods, for the workers of a
  machine (protocol#295). `ControlMethods.WorkersList`,
  `ControlMethods.WorkersAdd`, `ControlMethods.WorkersRemove`,
  `ControlMethods.WorkersGive` and `ControlMethods.WorkersWithdraw` are for the
  workers this machine runs: each is a `MachineWorker`, which can be added,
  removed, and switched on or off for one knowledge base.
  `ControlMethods.IdentityWorkersList`, `ControlMethods.IdentityWorkersGrant`
  and `ControlMethods.IdentityWorkersRevoke` are for the workers that other
  people run and one knowledge base lets in, each an `IdentityWorker`.
- `StackStartParams`, `StackStopParams` and `LogsFollowParams` take a `Worker`,
  the name of the one worker that is meant. `ServiceStatus` and `LogRecord`
  have it too, for a worker's row and a worker's line (protocol#295).
- `WorkerPool` states the `Workers` a machine provides beside those of its
  knowledge bases, each with the engine of each kind of job, as `JobEngines`
  has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `RepresentationNotAcceptable`: a 406's body, which says why a resource has
  nothing of the media type asked for (protocol#339).

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`.
  `ServiceTables.ArchivistLayout` names it, as `Folder`, and says where its
  project file and its stack's documents are, as `ProjectFile` and `Stack`.
  `ServiceTexts.ArchivistLayoutStackInference` gives the place of an Inference
  document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `ServiceTexts.ArchivistLayoutStreamsResourcePath` and
  `ServiceTexts.ArchivistLayoutChosenFilesAnchoredTextPath` give the paths.
- **Breaking:** `Xynolog.Protocol.ProtocolData` and the types it reads
  Protocol's test tables as are gone from the package: only this repository's
  tests read Protocol's printed tree, through a loader of their own. The types
  of the tables the SDK carries stay, in `Xynolog.Types`.
- **Breaking:** Protocol c307272 (protocol#267):
  `ResourceDescriptor.OriginatedFrom` and `ScoredResource.OriginatedFrom` are
  a `ResourceOrigin`, where each was a `string` that no released service
  wrote. A reader built on an SDK of 0.8.4 or earlier refuses a reply that
  holds one. `YieldCreateCommand` and `ResourceCreatedPayload` gain the same
  member, null unless it is stated.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `Job.StatusAsync` gives a `Xynolog.Types.Job`, where it gave a
  `JobStatusResponse`, which is gone with its `JobStatusResponseStatus`. A
  `switch` reads it as the state it is in, such as
  `Job.JobComplete(var complete)`. Its id, type, requester and creation time are
  in its `Metadata`, and its `Params` are there too. A dispatcher that answers
  the old shape is refused: a follower that asks one for a job's status ends
  with `error`. `Job.CancelAsync`, which takes an `instrument`, answers with a
  `JobReply` (protocol#328).
- **Breaking:** a `YieldJobDone` states its `Citations`, those made, and its
  `CitationsDropped`, those the model wrote that were not (protocol#271). Both
  are `required`, so an initializer that leaves one out does not compile, and a
  completion without them is refused.
- **Breaking:** `IJobNamespace` has `Announce`, `CompleteAsync`, `CreateAsync`,
  `ListAsync`, `ReleaseAsync`, `TakeAsync` and `WorkersAsync`,
  `IYieldNamespace` has `AnchoredText` and `DelegateAnchoredText`, and
  `IBrowseNamespace` has `ProfilesAsync`, which a class of a caller's own that
  implements one must have too.
- **Breaking:** a representation's `Rel` says only what it is for
  (protocol#277). `RepresentationRel` is `Display`, `Source`, `Thumbnail`,
  `Preview`, `Optimized`, `AnchoredText` or `Other`; `Original` and `Derived`
  are gone. What the SDK reads of a resource's primary representation, such as
  the `MediaType` of a `TabCheckReady` and the format a clone is made in, it
  reads of the display, wherever it is listed, where it read the first. A
  resource with no display has none, and no other stands in for it. An SDK at
  this version refuses a resource whose representation a service still calls
  `original`, and an older SDK refuses every resource whose display says
  `display`.
- **Breaking:** the `Memory` of a stack document's `ResourcesLimits` is a
  `MemoryLimit`, where it was a `string` (protocol#281).
- **Breaking:** `Upload` is `Upload<T>`, of the answer it gives when awaited.
  `Yield.Resource` returns an `Upload<CreateResourceResponse>`.
- **Breaking:** `IYieldNamespace` has `Representation`, and
  `IBrowseNamespace.ResourceRepresentationAsync` and
  `ResourceRepresentationStreamAsync` take a `checksum` before their
  `cancellation`, which a class of a caller's own that implements either must have
  too. `HttpContentTransport.GetBinaryAsync` and `GetBinaryStreamAsync` take it
  there as well, so a call that gives any of the four its `CancellationToken` by
  position names it: `cancellation: token`.
- The live queries that show resources, `Browse.Resource`, `Browse.Resources`
  and `Match.Resources`, ask again on `yield:representation-added` and
  `yield:representation-removed`: when a file is added to a resource or removed
  from it.
- An upload's form names its file in UTF-8, in a quoted `filename` alone, with a
  quote or a backslash in it escaped, and a line break written `%0D%0A`. A name
  beyond ASCII was sent as an encoded word with a `filename*` beside it, and a
  blank name, or one that holds a quote, ended the upload with an
  `ArgumentException`.
- An upload takes a `Format` with parameters, such as
  `text/plain; charset=utf-8`, which ended it with a `FormatException`. One that
  is no media type ends it with a `TransportError` of code `error`, before any
  of it is sent.
- **Breaking:** a `Delegation` gives the job itself, and is of no type parameter
  (protocol#328): read, a `Xynolog.Types.Job` each time the queue has changed
  it, as it was asked for first, and awaited, the `JobComplete`. It gave a
  `JobEvent<T>` for each frame a worker sent. A job that waits again after a
  failure is given as that, with its `LastAttempt`, and a job that failed or was
  cancelled is given before the follower throws it. A follower gives up on no
  job by itself: whoever has it may be a person. So `Yield.Delegate` takes no
  stall deadline.
- **Breaking:** `Job.Claim` takes a `Worker`, and a `ClaimOptions` holds waits
  alone, so it may be left out. It took what the worker accepts (protocol#328).
- **Breaking:** a held job has no `StartAsync`: claiming it is what starts it.
  Its `CompleteAsync` and `FailAsync` give a `JobReply` once the queue has
  answered, and say the end again until it does, where they returned once it was
  sent. A held job has no `CancelAsync`: asked to stop, it says `ReleaseAsync`.
  Its `AnnotationId` is gone, the attempt is its `Record`'s, a `JobAttempt`, and
  `Cancelled` is cancelled as well when the queue no longer has the job held in
  this attempt (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** a `MarkJobDone` states what was `Found` and not what was
  persisted, and a `YieldJobDone` names no resource: the job's `Made` says what
  the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and its `Instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `Attempt` beside the `JobId` (protocol#328).
- **Breaking:** `Mark.AnnotationAsync` takes a `MarkAnnotationRequest`, where it
  took a `CreateAnnotationRequest`. It has the same members, and a `JobId` and an
  `Attempt`, by which whoever took a job by hand says that the annotation is for
  it (protocol#328).
- **Breaking:** a `MarkStateUnit` and a `YieldStateUnit` hold the `Job` as it
  stands, which `DismissJob` lets go of, in place of its id, its progress and
  its outcome, and `RequestDelegate` and `Generate` take `askedOf`
  (protocol#328). A unit asks for each job as it is told to, and waits for no
  answer to the one before.
- **Breaking:** `BusRequestErrorCode` has `NotRegistered`, of a claim by a
  worker the queue was not told of, and no `Unauthorized`: no account is refused
  a claim for what it is (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** an `EngineEntry` and an `EngineWithLimits` have no `Jobs`:
  `Job.WorkersAsync` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- **Breaking:** a held job's `CommitAsync` that nobody answered is sent again,
  for up to two minutes from the call, where the SDK asked whether the batch's
  last annotation was recorded (protocol#302). A sending waits
  `ClaimOptions.MarkCommitTimeoutMs`, and the commit twice that; the new
  `ClaimOptions.MarkCommitAgainMs` is how long after any other failure it is
  sent again. An answer that cannot be read is still no yes: the commit is sent
  again once, where it failed at once, and then fails with `error`. Ending the
  job, or stopping the worker, does not wait for a commit, and one still waiting
  fails with `BusRequestErrorCode.Closed`, `bus.closed`. `DurabilityEvidence` is
  gone, with the `Durability` of `JobCompletedPayload` and `JobFailedPayload`.
  `WorkerRules.JobCommitChannels` are only the replies of `mark:commit`: a
  worker that asks for an annotation itself names the replies of
  `browse:annotation-requested` too.
- The name a clone's content is stored under never ends in `.dat`, which no row
  of the registry states: a media type the registry has no row for is an error.
- Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`, which
  `SupportedMediaType` gains as `AudioMp4`.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `MarkArchiveCommand` has no `StorageUri` and no `KeepFile`, and
  `MarkUnarchiveCommand` has no `StorageUri`. `Mark.ArchiveAsync` and
  `Mark.UnarchiveAsync` never sent one. The service text
  `ArchivistMessagesRefusalsUnarchiveWithoutFile` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `Yield.Resource` and `Yield.CreateFromTokenAsync` fail for such a place, and a
  generation that names one fails once its content is made. `ServiceTexts` gains
  the words of the refusal, `ArchivistMessagesRefusalsStorageUriHidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `ServiceTexts` gains the words of the refusal,
  `ArchivistMessagesHttpContentRangeNotSatisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `OfSpan` and `OfResource`, which `AnnotationTools.AnnotationOfSpan`
  and `AnnotationOfResource` build from, have no `Generator`, nor do
  `PutBinaryRequest` and `YieldCreateCommand`. An annotation that states a
  `Creator`, a `Generator`, a `WasAttributedTo` or an `Instrument` of its own is
  refused. What a generator's `Provider`, `Model` and `Parameters` said, an
  `Instrument` says in its `Provider`, `Name` and `Settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `AgentSoftware` has no `Provider`, `Model` or `Parameters`, and `AgentPerson`
  no `Nickname`, `Email`, `EmailSha1` or `Homepage`; neither has
  `AdditionalProperties`. `AgentOrganization` is gone. An agent's `Id` is
  required. The `Generator` of an `Annotation`, a `ResourceDescriptor` and a
  `ResourceCreatedPayload` is one agent, never a list, and a
  `ResourceClonedPayload` has one; both payloads always state `Generator`,
  `Creator` and `WasAttributedTo`. This SDK refuses an agent that has any other
  member, as a log written by an earlier release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: the gateway refuses an emit of one. A worker's account needs no
  role.
- **Breaking:** a type of your own that implements `IFrameNamespace`,
  `IMarkNamespace`, `IBindNamespace` or `IHeldJob` must take the `instrument`
  too. It stands before the `CancellationToken`, so a call that gives none names
  the token: `cancellation: token`.
- Of the refusals in `ServiceTexts`,
  `ArchivistMessagesRefusalsAnnotationWithProvenance` takes the place of
  `ArchivistMessagesRefusalsAnnotationWithCreator`,
  `ArchivistMessagesRefusalsExecutorNotSoftware`,
  `ArchivistMessagesRefusalsGeneratorNotExecutor`,
  `ArchivistMessagesRefusalsMultiAgentAnnotation` and
  `ArchivistMessagesRefusalsMultiAgentCreate`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` requires a `StorageUri`, and
  `Yield.CreateFromTokenAsync` sends it as it is given. The SDK made the place
  from the clone's title, at the root of the working tree, so two clones with
  one title shared a file, and a title with no letter a to z and no digit
  failed.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave a plain `Task`. `Frame.AddEntityTypeAsync` gives
  `true` for a type the knowledge base did not have, and
  `Frame.AddTagSchemaAsync` for a schema that is new or differs from the one
  under its id; each gives `false` where there was nothing to change.
  `Frame.AddEntityTypesAsync` gives the types that were new, in the order they
  were given. The interface `IFrameNamespace` says so too, for a class of a
  caller's own that implements it. An Archivist that does not say is refused.
- **Breaking:** an add that changes nothing is not recorded, and
  `frame:entity-type-added` or `frame:tag-schema-added` does not follow it
  (protocol#296). Go by what the call gives, and do not wait for the event.
- **Breaking:** the record has a log for each resource, one for the vocabulary,
  and one for each person and agent, where the last two shared one under
  `__system__` (protocol#296). `ArchivistLayoutStreams` takes the place of
  `ArchivistLayoutEventStream` and `ArchivistLayoutSystemStream`,
  `ArchivistLayoutProjections` that of `ArchivistLayoutSystemProjections`, and
  `ArchivistLayoutStreamsResourceTree` that of
  `ArchivistLayoutEventStreamTree`. An `ArchivistStream` has the `Name` of its
  log, where it had a `ResourceId`. `SmelterApplied` and `WeaverFolded` state
  which kinds of log each service follows, as `Follows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `ServiceTexts`, `ArchivistLayoutStreamsResourcePath`
  takes the place of `ArchivistLayoutEventStreamPath`,
  `ArchivistMessagesHttpResourceEventsBadRequest` that of
  `ArchivistMessagesHttpEventsBadRequest`, and
  `ArchivistMessagesHttpResourceEventsReadFailed` that of
  `ArchivistMessagesHttpEventReadFailed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `Yield.Resource` and `Yield.CreateFromTokenAsync` fail as `conflict` for a
  place where a file of other bytes is, or where a resource has one, though it
  be archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `ServiceTexts` gains the words of the refusals,
  `ArchivistMessagesRefusalsStorageUriTaken`,
  `ArchivistMessagesHttpUploadPlaceEmpty` and
  `ArchivistMessagesHttpRepresentationPlaceEmpty`.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `ReferencedBy` of a `GetReferencedByResponse` is of
  `IncomingReference`s, each an `IncomingReference.AnnotationReference`, whose
  `AnnotationReference` takes the place of
  `GetReferencedByResponseReferencedByItem`, or an
  `IncomingReference.ConversationReference`. Each says which it is by its
  `Kind`, and a reply whose references have none is refused.
- **Breaking:** `IYieldNamespace` has `Message`, `TurnAsync` and `GivenText`,
  `IMarkNamespace` has `NameConversationAsync`, and `IBrowseNamespace` has
  `Conversations`, `Conversation` and `ConversationRun`, which a class of a
  caller's own that implements one must have too (protocol#303).
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other. A text a
  model is given carries none, and the client does not send it again but with a
  renewed credential (protocol#303).
- **Breaking:** the client makes the address a player is given, and it opens one
  file (protocol#314). `Auth.MediaUrlAsync(resourceId, checksum)` takes the
  place of `Auth.MediaTokenAsync(resourceId)`, and
  `HttpTransport.GetMediaUrlAsync` that of `HttpTransport.GetMediaTokenAsync`.
  `IAuthNamespace` has the new one, which a class of a caller's own that
  implements it must have too. It gives a `MediaUrl`, whose `Url` opens the file
  of the resource that has that checksum, for an image, a media player or a
  download link, which are given an address and nothing else. The address is
  good for its `ExpiresInSeconds`, counted from when it was asked for. A media
  token opened every file of its resource, and the caller wrote the address it
  went in. `MediaTokenRequest` requires a `Checksum`, and `MediaTokenResponse`
  an `ExpiresInSeconds`. It needs a gateway of the same Protocol: the answer of
  an earlier one is refused.
- The sdk conformance driver takes `media-url` in place of `media-token`, for
  Protocol's `sdk/wire/media-url`, and `ConformanceStepBackendBackend` gains
  `AddressOpened` (protocol#314).
- `Mark.Delegate` and `Yield.Delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a
  drop, an announcement was refused, or the queue let go of the job. An ask that
  failed and may yet be answered is made again after `JobAskAgainMs`.
- **Breaking:** the `JobId` of a `JobError` is a `JobId`, where it was a `JobId?`
  that a generation which stalled could leave null (protocol#309).
- **Breaking:** the `JobStatusPollMs` of `ClientTiming` is `JobAskAgainMs`, and
  how long a `JobsStateUnit` waits to list again after a failure that may pass,
  as before (protocol#309).
- **Breaking:** `BusChannels.ChannelFacts` takes the place of
  `BusChannels.ChannelSchemas`, which gave a channel's `Validate`, and of
  `BusChannels.PersistedEventPayloads`, which gave the `Payload` of an event of
  the record's `ChannelShape.StoredEvent`.
- `BusRegistry.BridgedChannels` names the channels it did, in the order of the
  bus registry's event map.
- **Breaking:** `Browse.ResourceAnchoredTextAsync` reads the text from the
  resource's files, and never waits (protocol#307). It is one request, for the
  resource with `Accept: application/vnd.xynolog.anchored-text+json`, and the
  knowledge base chooses the text that was read from the display's present bytes
  (protocol#339). An answer is never `Unknown`: a resource nobody has is a request
  that fails. `HttpContentTransport.GetAnchoredTextAsync` makes that request.
- `Browse.ResourceGraphAsync` asks for the resource with
  `Accept: application/ld+json` (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `HeldYieldJob`'s `Description` and the `Params` of a
  `YieldJobDescription` are each a `YieldJobParams`, which is a
  `GenerationJobParams` or an `AnchoredTextJobParams`, and a `yield` job's result
  may be an `AnchoredTextJobDone`.
- **Breaking:** a `YieldJobFilter` has `Params`, which say what the jobs it admits
  yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `Engine` of a `WorkerEngineHealth` may be null: a worker's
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
  `lastEventId`, so `LastSeenId` of a `BusResumeGap` is a `string?`.
  `Metadata`, a `BusResumeGapMetadata?`, is new, and its `SequenceNumber` is
  the last event the gap stands for.
- A resource's name has at least one character and at most 1,024
  (protocol#338): the `Name` of a `PutBinaryRequest` and of a
  `CreateFromTokenOptions`, and the `Title` of a `GenerationJobRequest`, which
  the document a job writes is called by. What an act was done with is bounded
  too: at most 16 of `Instrument`, each with at most 64 `Settings`, whose names
  have at most 64 characters, and at most 256 characters in its `Name`, its
  `Provider`, its `Version` and each text among its settings. The `Model` of an
  `Engine` has at most 256 too. A knowledge base refuses what is longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `ExtractionDeclinedReason`, `JobDeclinedReason` and `SmeltSettledReason` gain
  `LanguageNotTaken`. An SDK of 0.8.4 or earlier refuses a reply that says so.

### Removed

- **Breaking:** `Job.PollUntilCompleteAsync`, `JobPollOptions` and the
  `JobSilenceMs` of `ClientTiming` (protocol#309). `Mark.Delegate` and
  `Yield.Delegate` give a job's end when it comes, and a `JobsStateUnit` each
  change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): the streams `Job.Queued`, `Job.Progress`,
  `Job.Complete` and `Job.Fail`, with `JobEvent<T>`, `JobCompleteCommand` and
  `JobFailCommand`; `JobErrorCode.Stalled`; the stall deadline of a generation;
  `mark:delegate-timeout` and its `MarkDelegateTimeoutEvent`, which a
  `MarkStateUnit` said when its job was silent; and `WorkerRules.WillRetryAfter`,
  for the dispatcher alone decides whether a job is tried again. `Job.Announce`
  gives each job as it stands.
- **Breaking:** `Claims.Health` (protocol#328). `Claims.Vitals` is what a worker
  can say of itself, and its `Worker` has its `Engine` and `Limits`, which a
  `WorkerEngineHealth` is made of.
- **Breaking:** the realm's role `xynolog-worker` (protocol#328): the queue asks
  who a worker is, and for no role.
- **Breaking:** the namespace `Xynolog.Discovery`, its `LauncherDiscovery` and
  `DiscoveryTransport` (protocol#317). They read the document a launcher wrote
  of the knowledge bases it manages, for Xynolog's web app, and both are gone.
  The document's types leave `Xynolog.Types` with them: `DiscoveryDocument`,
  `DiscoveryState`, `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so
  does `ClientDiscoveryAbsent`, the table of those reasons. What a launcher
  manages is its control API's to say, in a `KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317):
  `ServiceRole.Browser` and `SettingsPathParamsDocument.Browser`, and its stack
  document's types, `Browser` and `BrowserSpec`. A launcher released before
  this still names the role in its status, so a program that reads one moves
  with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): `ArchivistRoutes.GetResourceJsonLd` and
  `ServiceTexts.ArchivistMessagesHttpJsonldNotFound`. A resource's own address
  gives its description to who asks for `application/ld+json`.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `AnchoredTextEntry` and the other types of an entry, its
  stamp and its write; the reason `Unknown` for a text's absence; the channels
  `smelt:rebuild-anchors`, `-ok` and `-failed`; `PdfsAtOnce` and `AnchoredTextDir`
  of the services' settings; the functions of `ServiceTexts` for what is gone; and
  the span `content.get_anchored_text`.

### Fixed

- No number in the `viewrect` of an annotation that
  `AnnotationTools.AnnotationOfSpan` builds is written with an exponent, which no
  reader takes. A very small one was written as `5E-05`, and the annotation was
  then shown nowhere.

## 0.8.4

### Added

- `Xynolog.Refusals.Said`: what every SDK says of a `Fault`, in the words of
  Protocol's `client/fault-words.json`, as an extension method. It was
  internal. A service can refuse its settings document in the words a
  transport refuses an answer in.
- `Xynolog.KnowledgeGraphs.DeriveViews`: the flat views of a knowledge
  graph's main resource, read off the graph as the generated
  `Xynolog.Types.KnowledgeGraphViews`: its connections (`GraphConnection`),
  the resources that cite it (`GraphCiter`) and their count, and the entity
  types of the annotations on it but the focal one. Each connection's and
  citer's `ResourceId` is a `ResourceId`, so it throws a `FormatException`
  on a citer or a connection's target that is no resource's id. Protocol's
  `librarian/derive-views-cases.json` holds it.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `KnowledgeGraphViews`, `GraphConnection` and `GraphCiter`: the types of
  Protocol's component schemas of a knowledge graph's views (protocol#176),
  generated as every component's is.
- The worker conformance driver runs an operation given `continuing`, a W3C
  `traceparent`, as a worker's code serving something else runs it: in a
  span of its own, `elsewhere`, in that trace, with no `job.id`, and not in
  its span for the job, for Protocol's `worker/job-trace-elsewhere`.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `Xynolog.Types.ConformanceHeldJob`, with its `description` of either verb:
  the job a worker driver's claimed line reports (protocol#184), every member of
  `HeldJobRecord` and the held job's `description`.
- `Xynolog.Protocol.ProtocolData`: a loader for each thing Protocol prints
  that a test reads, each given the root the printed tree is laid at. Each
  table is read as the type the SDK already has of it. A table the SDK has no
  type of is read as a type written from the table's model, in
  `Xynolog.Protocol`. Each schema is read by its `$id`, and each OpenAPI
  document and each case of the sdk and worker suites as the JSON it is.
  `Tables` and `SchemaIds` list them.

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
  kind of id. `Identity.KbDid` returns a `Xynolog.Identifiers.KbDid`, the type
  `LibrarianHealth`, `SmelterHealth` and `WeaverHealth` take for `Kb`, where it
  returned a `UserId`. `KbDid` is made by `KbDid.Parse` and `KbDid.TryParse`,
  which refuse text that is not `did:web:` and a domain; the record
  `Xynolog.Types.KbDid` that held any text is gone. `ConnectionIdentity.Did` is
  a `KbDid`. At Protocol d4dc079 (protocol#198), so are `NewKnowledgeBase.Did`,
  `KnowledgeBase.Did`, `Expected.Did`, `DiscoveredKB.Did`, the `Did` of
  `CodespaceRoot`, `LocalRoot` and `KnowledgeBaseStatus`, `ExpectedDid` in
  `BeginAuthorizationOptions`, `SignedIn` and `PendingAuthorization`,
  `KbReadVerdictConflict.ObservedDid`, and `KbIdentityConflict.ExpectedDid`
  and `ObservedDid`, where each was a `string`.
- **Breaking:** a received or stored JSON text holding, anywhere and whether
  or not a schema names its member, a number IEEE 754's rounding takes past
  the greatest finite double (`1e400`, `-1e400`, an integer of 400 digits,
  `1e9223372036854775808`) is no JSON off the stream too (F478). A
  response's body is refused with a `TransportError`, an issuer's answer is
  invalid JSON, a discovery document is `notJson`, a kept cache's document
  keeps nothing, a registry's stored value is none, and a token's claims are
  none, so it has no `exp`. Before, a body, a kept cache's value, an
  issuer's answer or a discovery document held such a number in a member its
  type never reads, as its text, and writing a body or a kept value back
  threw; a discovery document holding one as its `version` or a `port` was
  `invalid`; a kept cache's entry with one as its key was dropped and the
  entry beside it kept; and a token's other claims were still read. The sign-in
  store already refused it. `1.7976931348623157e308` is still a number. A
  raw character below U+0020 in a string (F483) is refused by each of these
  readers, as System.Text.Json already refused it, and the stream refuses a
  line holding one, which `bus/frame-cases.json` now holds.
- **Breaking:** an annotation's id refuses a body holding a whole number
  past 2^53 (9007199254740992) in magnitude, at the exact value its text
  states and whether or not a double holds it (`9007199254740993`,
  `9007199254740993.0`, `9.007199254740993e15`, `9007199254740994`, 2^63,
  `1e21`, a `double` 9007199254740994 or a `decimal` or `ulong` past it):
  no id is derived, and it throws `ArgumentException`, as a number that is
  not whole does. Before, it wrote the number's digits. One from -2^53 to
  2^53 is its digits as before, and a number whose exponent is vast is
  refused without being expanded. The builders' bodies hold no number, so
  no builder meets the refusal. `Xynolog.Protocol.AnnotationsIdCasesCasesItem`,
  a case of Protocol's `annotations/id-cases.json`, is a closed record whose
  cases are `Derived`, a case with its `id`, and `Refused`, one whose body
  is refused.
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
  `Xynolog.Types.ConformanceHeldJob`, not `HeldJobRecord`: a worker driver's claimed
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
  `Xynolog.Protocol.BusRegistryTable` gains `MayEmit`,
  `ProtocolData.AnnotationsRegionCases` reads the new table, and
  `Xynolog.Services.ServiceTexts` gains `GatewayMessagesMessagesNotEmitted`
  and `GatewayMessagesMessagesEmitForbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- The SDK's tests read Protocol's tables, schemas and conformance cases
  through `ProtocolData`, from the printed tree the test project names once,
  and no longer copy `specs/src` and `conformance` into their output. A
  conformance case is named by its name in its suite, not its file.
- Protocol 88fd682 (protocol#221): an account has one token in a process.
  `ClientClockCasesSubject` gains `SharedAccountToken` and
  `RefusedAccountToken`, Protocol's clock cases of an agent and another
  client of its `ServiceToken` signing in on one grant, and of a token that
  falls due or is refused renewed for both by one; `ClockCasesTests` runs
  them. `AgentToken` already renewed its token by naming the one it holds,
  so nothing the SDK does changes.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `Neo4jUri` is new: the type of `Neo4jGraphConfig`'s `uri` and of a knowledge
  base's external graph store's, each a string before. `NeptuneGraphConfig`
  and `GraphConfig`'s Neptune variant are gone, and Protocol's graph codec
  cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `ProtocolData.GraphStoreCases` reads
  Protocol's new `graph/store-cases.json`, what a graph store answers after a
  history of writes, as `GraphStoreCasesTable`. No SDK reaches a graph store,
  so the SDK runs none of its cases. protocol#223 and protocol#224 change
  nothing the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `WorkerMessages.Factory` is new, of
  `WorkerMessagesFactoryItem`: the refusals of the factory that makes an
  engine's client. So are `WorkerMessages.Said`, of `WorkerMessagesSaidItem`,
  and `WorkerMessages.StopDetails`, of `WorkerMessagesStopDetailsItem`: the
  words an Anthropic refusal's `{said}` and a withheld answer's `{why}` are
  made of. `ServiceTables.LibrarianMessages`, a `LibrarianMessages`, holds the
  words of the Librarian's refusals to start.
  `ServiceTables.InferenceProviderKeys`, an `InferenceProviderKeys`, says of
  each provider, by its name, whether it takes a key (`always`, `where-set` or
  `never`) and what it is called, each an
  `InferenceProviderKeysProvidersValue` whose `Key` is an
  `InferenceProviderKeysProvidersValueKey` and whose `Called` is a text.
  `ProtocolData.LibrarianMessages` and `ProtocolData.InferenceProviderKeys`
  read the two tables from Protocol's tree. `ServiceTexts` gains a function
  for each new text: the factory's, such as
  `WorkerMessagesFactoryKeyRequired(called)`; the Librarian's own refusals to
  start, `LibrarianMessagesBoot*`; the Worker's
  `WorkerMessagesBootApiKeyUnnamed`, `WorkerMessagesBootCatalogueRefused` and
  `WorkerMessagesBootProviderUnmade`; `WorkerMessagesErrorsNoCeilings`,
  `WorkerMessagesErrorsAnthropicLimitsUnanswered` and
  `WorkerMessagesDetailsNotAnObject`; `WorkerMessagesSaidAnthropic`,
  `WorkerMessagesStopDetailsCategory` and
  `WorkerMessagesStopDetailsExplanation`; and the fields of the inference
  drivers' and limits answers' logged rows. The doc comments of
  `InferenceLimits`, `InferenceProvider`, a generation's `temperature` and
  each engine's `apiKeyEnv` say more, as Protocol does. protocol#227 and
  protocol#229 leave `Neo4jUri`'s pattern as it was, and its doc comment says
  why no `bolt+ssc://` is reached.
- Protocol a8f430c (protocol#232, protocol#233): the Weaver's refusal to start
  without a service account and the messages it logs that a reader relies on
  are rows, and so are the words every SDK says a value's first fault in.
  `ServiceTables.WeaverMessages`, a `WeaverMessages`, holds the Weaver's, and
  `ProtocolData.WeaverMessages` reads it from Protocol's tree. `ServiceTexts`
  gains a function for each placeholder of a logged field,
  `WeaverMessagesLogged*`, such as
  `WeaverMessagesLoggedRebuildMalformedFieldsError(fault)`. What the SDK says
  of the first fault of a value it refuses is generated from Protocol's new
  `client/fault-words.json`, word for word what it was. The SDK types no table
  of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `Gather.ReferencedBy` takes filters, a `ReferencedByFilters` of
  `motivation`, `offset` and `limit`, after the resource, and none where it is
  left out, and answers a `Cached<GetReferencedByResponse>`, where it answered
  the list of them all. A page has 50 of them where no limit is stated, and 100
  at most, and its `Total` counts them all. The live query is kept per resource
  and filters, and an event that asks again for what refers to a resource asks
  again for each page of it held. The `browse_related` tool takes `limit` and
  `offset`, and answers `total`, `offset` and `limit` beside its page. A
  `GatheredContext` states the most nodes, edges, related texts, similar
  passages, suggested references and entity types it holds: one with more is
  refused as malformed, as is any object with more members than its schema's
  `maxProperties`, which the SDK now reads.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `ServiceTexts` gains a function for each new
  text: its three errors, such as `WorkerMessagesErrorsPdfUncompiled(said)`,
  what is said of a compile that was ended, and the fields of its logged rows.
  The worker's prompt cases hold a prompt that asks again for a PDF whose
  source did not compile, with what it hands back (`WorkerPromptCasesRepair`).
  The `count` element of `worker/answer-formats.json` states no `minimum` and
  no `maximum`. The doc comments of the worker's messages say more, as Protocol
  does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `LibrarianMessages` gains `Logged`, and
  `ServiceTexts` a function for each text a row fills, such as
  `LibrarianMessagesLoggedTextScoresFieldsResources(resources)`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `ServiceEnvironmentBootRefusalsRefusalsInvalid` of `ServiceTexts` writes that
  line, and its last parameter is `fault`, where it was `members`: the
  document's first fault in the words of Protocol's `client/fault-words.json`,
  in place of a line for each way the document is not its schema's. A call that
  gives its arguments by position still compiles, and says the wrong thing
  until it is given the fault. The functions that wrote those lines are gone:
  `ServiceEnvironmentBootRefusalsMembersMissing`,
  `ServiceEnvironmentBootRefusalsMembersUndeclared`,
  `ServiceEnvironmentBootRefusalsMembersOther`, `WorkerMessagesReasonsMissing`
  and `WorkerMessagesReasonsOther`. So are `WorkerMessagesBootInvalid` and
  `LibrarianMessagesBootInvalid`:
  `ServiceEnvironmentBootRefusalsRefusalsInvalid` writes a Worker's refusal,
  given `worker` and `WorkerConfig`, and a Librarian's, given `librarian` and
  `LibrarianConfig`. The types `ServiceEnvironmentBootRefusalsMembersItem` and
  `WorkerMessagesReasonsItem` are gone with `Members` of
  `ServiceEnvironmentBootRefusals` and `Reasons` of `WorkerMessages`. The table
  of the shared refusals lists the Smelter among its `services`, and the
  Weaver's `boot` has the rows `unnamed`, `unreadable`, `not-json`, `invalid`
  and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `ServiceTexts` gains a function for each
  text a row fills, such as `WorkerMessagesLoggedClaimDeclinedFieldsDomain`.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `ServiceTexts`, `WorkerMessagesErrorsRefused` is the
  error of a generation a provider refused, given what the provider is called,
  the status and the message, in place of `WorkerMessagesErrorsOllamaRefused`,
  `WorkerMessagesErrorsAnthropicRefused` and `WorkerMessagesSaidAnthropic`.
  `WorkerMessagesErrorsLimitsRefused`, `WorkerMessagesErrorsLimitsUnanswered`
  and `WorkerMessagesErrorsLimitsUnstated` are the errors of learning a model's
  limits, given what was asked, such as `WorkerMessagesSaidLimitsFromOllama`,
  in place of `WorkerMessagesErrorsOllamaLimitsRefused`,
  `WorkerMessagesErrorsAnthropicLimitsRefused`,
  `WorkerMessagesErrorsAnthropicLimitsUnanswered`,
  `WorkerMessagesErrorsNoContextLength` and `WorkerMessagesErrorsNoCeilings`.
  `WorkerMessagesErrorsWithheld` takes `reason`, the provider's word for why,
  before `why`, and `WorkerMessagesLoggedWithheldFieldsStopReason` takes it
  too, where it took nothing. The functions of the log lines of a generation
  asked for and answered no longer name Anthropic, so
  `WorkerMessagesLoggedAnthropicAskedFieldsModel` is
  `WorkerMessagesLoggedAskedFieldsModel`, and those of a refused one are named
  `WorkerMessagesLoggedGenerationRefusedFieldsStatus` and the like, where they
  were named `WorkerMessagesLoggedOllamaRefusedFieldsStatus`. The keys of
  `Providers` in `InferenceProviderKeys` are each an inference provider, a
  string before.
- Protocol ce5d8f8 (protocol#245): `ProtocolData.InferenceDriverCases` reads
  Protocol's new `inference/driver-cases.json`, what a driver of Google, OpenAI
  or Together sends and how it reads each answer, as
  `InferenceDriverCasesTable`. No SDK calls a provider, so the SDK runs none of
  its cases. `ServiceTelemetryTelemetryMetricsItem` gains `Unit`, what a
  metric's values are in.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. The `job` rule of
  `ClientTables.RetryRules` lists the status. Nothing the SDK does asks that
  rule.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `LibrarianHealth` requires `Stream`, `Stores` and
  `Models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `LibrarianStoreAsked` and
  `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256):
  `ServiceTexts.LibrarianMessagesBootSchemaUnheld` is a Librarian's refusal to
  start with a model that holds no reply to a schema.
  `ServiceTables.LibrarianPlaces` is `librarian/places.json`, how many requests
  of a channel it answers at once and how many wait, and
  `ServiceTexts.LibrarianMessagesFailuresBusy` is what it says to one more. The
  other messages it logs of its own have a function for each text they fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `ProtocolData.IdentifiersLinkCases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as
  `IdentifiersLinkCasesTable`. The SDK writes and reads no link yet, so it runs
  none of its cases.
- Protocol 1e7bd6e (protocol#257): `InferenceLimits.ContextTokens` is the most
  input a model takes, which is its window but for a model of OpenAI's or
  Together's that the model catalogue says reads less.
  `InferenceDriverCasesModelsValue` gains `MaxInputTokens`, the most input a
  case's model reads, where the case states it.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- `HttpTransport` opens its stream once for a change it is opened with. A
  token given, or a resource subscribed, while the stream was being opened
  could be read into that stream and still wake it once it was open, so it
  opened again with the same credential and channels.

## 0.8.3

### Added

- `Xynolog.SchemaTexts`: the texts a service or the launcher validates
  against, each JSON as Protocol states it. `GatewayOpenApi` and
  `ArchivistOpenApi` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `ServiceSchemas` is the component schemas and the
  services' own, as JSON Schema draft 7. `ControlSchemas` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `StackSchemas` is the same for a stack document, and
  `StackKindSchemas` gives the `$id` of each kind's schema, with the project
  file's by its title.
- `ControlMethods.ErrorDataSchema` (`Xynolog.Control`): the `$id` of the
  schema a failed request's error data is read against.
- `ArchivistRoutes.ConnectSeconds` and `ReadSeconds` (`Xynolog.Services`): how
  long a caller waits for the Archivist, its document's `x-xynolog-limits`.
- `Xynolog.McpTools.Tools`: every tool `xynolog mcp` serves, in the order
  `tools/list` gives them, each a `Xynolog.McpTool` with its name, title and
  description, the client methods it calls, its `readOnlyHint` and
  `destructiveHint`, and its input schema and output schema (null where it
  answers in text alone), each JSON whose references name its own `$defs`.
  The type of Protocol's `mcp/tools.json`, the table they are derived from, is
  `Xynolog.Types.McpTools`.
- `Xynolog.BusChannels.ChannelSchemas`: each channel, by its name, and the
  component schema the gateway validates a payload emitted on it against, `null`
  where it validates none, for every channel of Protocol's `bus/registry.json`.

### Changed

- **Breaking:** `ControlMethod<TParams, TResult>` takes `ParamsSchema` and
  `ResultSchema`, and `ControlNotification<TParams>` takes `ParamsSchema`: the
  `$id` of each schema it is read against.

## 0.8.2

### Added

- `CodeVocabularies.ByName` (`Xynolog.Errors`), each vocabulary of Protocol's
  `errors/codes.json` by the name a schema's `x-xynolog-codes` names it by, with
  its codes in its order: a text such a schema states is a code of the
  vocabularies it names when it is one of their codes. The shape cases'
  `x-xynolog-codes` rows hold each code to it.
- `ClientTables.ControlServiceGroups`, Protocol's
  `control/service-groups.json`: the group each service role is in, as `xynolog
  status` shows them together and `--group` starts and stops them, each group's
  roles in the order status reads them. `ClientTables` holds the clients'
  tables, `RetryRules` among them, apart from the tables of Protocol the SDK
  reads itself.
- `Bus.AnswerAsync(operation, asked, handle)`, Protocol's `wire.answer`
  (bus/answer-cases.json): a service answers one request of an operation, as
  a typed read of its request channel gave it, under the request's
  correlation id. The handler runs in the request's trace; what it answers
  with goes on the result channel, and a `CommandFailure` it throws sends its
  `CommandError` on the failure channel as it is, any other exception a
  `CommandError` with the exception's message; a cancellation of the caller's
  own token is thrown again, and nothing is sent. A failure states again what
  the failure names as the request states it (`BusOperations.FailureFields`).
  A refusal is never handled: it is answered on the failure channel, "a frame
  on `<channel>` is not that channel's: " and its first fault, when it carries
  a correlation id and states what the failure names; otherwise it is not
  answered. It throws what the emit throws.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `ServiceTables.LibrarianFollowed`,
  `ServiceTables.SmelterApplied` and `ServiceTables.WeaverFolded`, and the
  messages more than one service logs are
  `ServiceTables.ServiceTelemetryMessages`. A confirmed knowledge base is
  logged from that shared row, so
  `ServiceTexts.ServiceTelemetryMessagesLoggedConfirmedFieldsDomain` and its
  `did` beside it take the place of
  `WorkerMessagesLoggedConfirmedFieldsDomain` and its `did`. The logger's
  simple line states its {message}, so
  `ServiceTexts.ServiceTelemetryLogLinesLoggerSimple` fills it.
- `Xynolog.Services.ServiceTexts`: a method for each text of the services'
  tables that is filled, beside `ServiceTables`. Each of the text's
  placeholders is a parameter, in the order they appear:
  `ServiceTexts.ArchivistMessagesRefusalsUnassignedJob(channel, jobId,
  resourceId)`. An event file's number is a `ulong`, written in the table's
  `digits`.
- The Librarian's answer formats (protocol#157),
  `ServiceTables.LibrarianAnswerFormats`, a `LibrarianAnswerFormats`, with the
  other tables the services keep to: the schema of one element a prompt asks a
  model for, by the prompt's name (`score`, `reference-suggestions`), as it is
  sent: the schema's body, without its `$schema` and `$id`.
- `Bus.Heard(channel, carried)`, Protocol's `bus.heard` (protocol#156): what
  a typed read of `channel` gives for one thing its transport carried. A
  program that reads several channels as one stream, in the order they were
  delivered, reads each frame as its channel's with it. What names another
  channel throws `TransportError` (`error`).
- `ReceivedBusFrame.Carrier`: the W3C trace context a delivered frame's
  `Trace` is, as `Delivered` carries it; null when it was delivered in none.
  A typed read of a channel gives the same in `Delivered.Trace`, which it
  took from a private conversion the record now holds.
- A held job gives its params as the worker read them, typed by its verb
  (`heldJob`'s `description`, WORKER-CONTRACT R3): `HeldMarkJob.Description`
  is a `MarkJobParams` and `HeldYieldJob.Description` a
  `GenerationJobParams`, each without what the dispatcher adds
  (`resourceId`, a tagging job's `schema`). Whoever holds the job reads its
  params there, not from `Params`.
- `BusChannels.PersistedEventPayloads`: each event of the record, by its
  type, and the component schema of the payload it carries, generated from
  the bus registry, as the other SDKs offer a recorded event's payload by its
  channel.
- The conformance driver runs `upload-held`, an upload of a file it writes
  and keeps, given as a `ByteSource.Held`, and `resize-held`, which rewrites
  that file, for the wire case `upload-held-resized`.
- `RetryRules` and its rules' types (`RetryRulesBoot`, `RetryRulesJob`,
  `RetryRulesTransport`, `RetryRulesRefresh`, `RetryRulesFollow`), Protocol's
  `retry/rules.json` typed by its own schema, as the other SDKs carry it.
- Each member of `DiscoveryAbsentReason` carries what it means as its XML doc,
  from Protocol's `client/discovery-absent.json`, as the other SDKs' do.
- `JobEventKind`, Protocol's kinds of a delegation's event.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `Xynolog.Control`: the launcher's control API. `ControlMethods` holds each
  method as a `ControlMethod<TParams, TResult>` and each notification as a
  `ControlNotification<TParams>`, typed by the models of what it carries, with
  the `Xynolog.Types.ControlSender` that sends a notification.
- `Xynolog.Services.ServiceEnvironmentVariable`: every environment variable a
  Xynolog service reads, beside its configuration document, a constant of its
  name (`XynologBusLog`). The bus log reads its variable by it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- Every error-code vocabulary Protocol states is a class of constants in
  `Xynolog.Errors`: `BusRequestErrorCode`, `TransportErrorCode`,
  `JobErrorCode`, `SessionErrorCode`, `SignInErrorCode`,
  `IdentityUnverifiableReason`, `SpanRefusal` and `ControlErrorCode`, so a
  caller compares an error's `Code` to `BusRequestErrorCode.NotFound` in
  place of `"bus.not-found"`.
- `Claims.Health(engine)` is the worker's `WorkerEngineHealth`, its vitals
  with the engine it runs and the jobs it accepts.
- `Xynolog.Services.ServiceTables` holds each table Protocol states for its
  services as the type its schema is: the environment a service reads and
  why it refuses to start, its telemetry and log lines, each service's
  messages, the jobs' budgets and storage, the bounds of the bus's replies,
  the embedding requests, the worker's answer formats, the gateway's media
  token and response headers, and the archivist's layout and default entity
  types. `ArchivistRoutes` names each operation of the archivist's HTTP
  surface as a `ServiceRoute`.
- `ControlRpcCode`, each code of `control/rpc-codes.json`, and
  `ControlErrorCode.Rpc(code)` and `ControlErrorCode.Retryable(code)`: the
  JSON-RPC code each control error code is answered with, and whether a
  request it failed is worth sending again, generated from
  `control/rpc-codes.json` and `errors/codes.json`.
- `LauncherDiscovery.DiscoveryUrlPath`, where a launcher's discovery document
  is, generated from `client/surface.json`.

### Changed

- Protocol 716b8d1 (protocol#170): the SDK runs its new rows. The frame-cases
  runner holds each refusal to the payload its row states, the frame's
  payload as it came or none, and a reply that is no JSON reaches no
  request; the number-cases and session rows read a number below the least
  positive double as 0, refuse an exponent no 64-bit integer holds, and give
  a token whose `exp` is NaN, Infinity or `1e400` no expiry. The SDK already
  did each: nothing it does changes.
- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord.Service` and `LogsFollowResult.Services` hold them.
- The gateway's headers are two groups, those its operations are asked with and
  those they answer with, which the HTTP transport names. A `Binary` runs
  Protocol's `json/binary-cases.json`: the standard base64 of its bytes,
  padded, as Protocol's `json/binary-cases.json` states.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  `HttpTransport`'s stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `malformed` at the member that holds
  it, where it delivered the frame with the number's text kept. The member
  is named as any fault's is, an array adding no step
  (`payload.items.share`). A fault of the frame's own is found first, and
  of two such numbers the first the line holds. The `FrameRefusal` is
  given to the channel's readers with no `Payload`, as is the refusal of a
  frame for a fault of its own whose payload holds such a number, and a
  request awaiting the frame's correlation id fails at once.
  `1.7976931348623157e308` is delivered.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an
  `attempt`, a page, a format version, a sequence number or a `limit` below
  1; a `RequestId` below -(2^53 - 1). `ConformanceFailure.Status` and
  `ConformanceStepWire.Status` are `HttpStatus?`, where they were `long?`.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- **Breaking:** a `number` member is written as ECMA-262's Number::toString
  writes its double, as RFC 8785 does (protocol#153,
  `json/number-cases.json`), by one converter every model writes its numbers
  through. Negative zero is written `0`, where it was `-0`; a whole number
  from 10^15 to below 10^21 as its digits (`1000000000000000`,
  `123456789012345680000`), where it was `1E+15` and
  `1.2345678901234568E+20`; a number from 10^-6 to below 10^-4 as a decimal
  (`0.00001`), where it was `1E-05`; and any other exponent with a lower-case
  `e`, a `+` only on a positive one and no leading zero (`1e+21`, `1e-7`),
  where it was `1E+21` and `1E-07`.
  - **Breaking:** the sign-in store (`tokens.json`) is written in the one
    layout every SDK writes, byte for byte, the text Protocol states
    (protocol#160): `JSON.stringify(value, null, 2)`'s two-space indentation
    and `"key": value`, `{}` and `[]` when empty, every object's members
    sorted by UTF-16 code unit at every depth, as RFC 8785 sorts them, each
    number by the rule above, and one closing `\n`. Members the SDK does not
    understand are sorted too, and their numbers are written by the rule
    (`1.0` read is `1` written), where they were written as read. A string
    escapes only `"`, `\` and the control characters, as `JSON.stringify`
    does, with lower-case hex (`\u001f`); it was System.Text.Json's default
    escaping, which escaped the HTML-sensitive characters (`<`, `>`, `&`, `'`,
    `+` and more) and every non-ASCII character. The members were in the order
    read and kept, and on Windows its lines ended in `\r\n`. The store's tests
    run Protocol's `layout` table: the text written for each document, and
    each file the store never writes over.
  - **Breaking:** a read of `tokens.json` that holds, anywhere, a number no
    double holds (`1e400`) now fails, as a read of a file that is not a JSON
    object does (protocol#168): `SignInStore.ReadAsync`, a stack's sign-in,
    and the read before a keep, a renewal or a forget. It was read, the
    number kept as the text it was read as, and only the write that followed
    was refused.
- **Breaking:** a number a payload carries without reading it is written by
  the same rule (protocol#154): each number of a `JsonElement` a model holds,
  as an emit's or a frame's payload, an open model's `AdditionalProperties`
  or a member such as `AgentSoftware.Parameters`. It was written as the text
  it was read as: a carried `3.0` as `3.0`, `1E2` as `1E2`, and
  `9007199254740993` as its digits. Now they are `3`, `100` and
  `9007199254740992`. Every model writes a carried value so, through the
  converters it writes its numbers through, on the wire and off it. The bus
  log shows a payload's numbers so too, where it showed them as read.
- **Breaking:** the SDK takes protocol#151, under which a conformance case's
  `telemetry` is `recorded` or `dropped`, where it was `true`, and a
  conformance driver's `frame` line carries the trace the frame was delivered
  in. The wire driver writes that trace (`ReceivedBusFrame.Carrier`). It
  installs its tracer and meter only when started with
  `OTEL_EXPORTER_OTLP_ENDPOINT`, where it installed them always, so a case
  with no `telemetry` runs with no tracer; under `dropped`, OpenTelemetry
  reads `OTEL_TRACES_SAMPLER` itself and drops every span. The worker
  driver, in the same process, runs under the same tracer.
- The analyzer's `SEM005` holds a library, as the SDK is, and not a program:
  the wire driver reads `OTEL_EXPORTER_OTLP_ENDPOINT`, which Protocol does
  not mark `sdk`.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. The bus log names an op by it, where it named it by
  its own `BusOp`.
- A bus log line shows the trace what it says travels in, as Protocol's
  `service-telemetry/log-lines.json` states: an emit's, an upload's and a
  read's, the trace the traceparent it is sent with names; a frame's, the
  trace it is delivered in. An emit's line was written before its span
  began, and a frame's before its recv span did.
- **Breaking:** a count is an integer, as Protocol states it: `Total`,
  `Offset` and `Limit` of `ListResourcesResponse`, `Total` of
  `GetAnnotationsResponse`, `GetAnnotationHistoryResponse` and
  `GetEventsResponse`, `ContextTokens` and `MaxOutputTokens` of
  `InferenceLimits`, and `MaxTokens` of `GenerationJobRequest` and
  `GenerationJobParams` are `long`, no longer `double`. A count with a
  fractional part, a negative one, and a page's `Limit` or a token count of
  0 are read as malformed, and a count is written as an integer.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `ConformanceStepBackendTurnedAway.Refused`
  holds `ConformanceStepBackendTurnedAwayRefused.Refused`, where
  `ConformanceStepBackendTurnedAway.Text` held a `string`.
- **Breaking:** the HTTP transport reads a frame's trace as W3C Trace
  Context reads one, as every SDK does. A `traceparent` of a version above
  `00` is read as `00` for its first four fields when what follows its
  flags begins with `-`, where one with more than four was no trace; a `00`
  has exactly four, and version `ff` and an all-zero trace-id or parent-id
  are no trace, as before. A `tracestate` that does not parse is discarded,
  and never affects the `traceparent`, where it was kept and handed on as
  the frame's `Trace.Tracestate`.
- The analyzer's `SEM005` lets the SDK read from the environment each
  variable Protocol's `service-environment/variables.json` marks `sdk`, from
  a list generated from the table, where it named `XYNOLOG_BUS_LOG` by hand.
- A request to the gateway that got no answer reaches it only as often as the
  SDK sends it (TRANSPORT-CONTRACT § Failures): one with no content is sent
  with empty content, so `SocketsHttpHandler` does not send it again by
  itself. A read the gateway closed unanswered reached it four times for
  each time the SDK sent it.
- A service account's client secret form posts the grant the generated
  `ClientSecretFormGrantType.ClientCredentials` names, where it spelled
  `client_credentials` by hand.
- **Breaking:** the client's namespaces are interfaces generated from
  Protocol's `client/surface.json`, `IBrowseNamespace`, `IMarkNamespace` and
  the rest in `Xynolog.Namespaces`: `XynologClient.Browse` and its siblings
  are typed by them, and the classes behind them are internal. What each
  method takes and gives is the table's, so:
  - `Mark.Delegate` and `Yield.Delegate` name their params `params_`, where
    they were `parameters`.
  - `Browse.FilesAsync` takes `string? dirPath` and
    `BrowseDirectoryRequestSort? sort`, each null where it is not given and
    then the root and by name, where they were given those as defaults.
  - `Frame.AddEntityTypesAsync` takes an `IReadOnlyList<string>`, where it
    took an `IEnumerable<string>`.
  - `Yield.Delegate`'s `stallDeadlineMs` is a `long?`, where it was an
    `int?`.
- `XynologBrowser` follows what another context writes to its storage as
  protocol#140 states it (`session/registry-cases.json`, `writtenElsewhere`,
  `openWrittenElsewhere` and `viewedWrittenElsewhere`). When a sign-in is
  stored elsewhere for the active knowledge base while it holds no session
  of it, it opens one over that sign-in; it ended a session whose sign-in
  was deleted elsewhere, and opened none. It holds what is open and last
  viewed in each knowledge base, and text written elsewhere that does not
  read as what its key keeps, or the key's deletion, leaves that as it is,
  where it showed none open and none viewed. Another context's sign-ins of
  knowledge bases not active, and its `activeKey`, change nothing it holds.
- The SDK takes protocol#137.
  - The bytes constructor is `ByteSources.ByteSourceOf(bytes)`, the one name
    `client/surface.json`'s `byteSource` module gives it in every SDK. No
    release had another name for it.
  - A held file states one length for its whole upload, the size it has
    when the upload begins: `started` and every `progress` report it, and a
    sending that finds the file another size fails the upload with a
    `TransportError` of code `error`, on the error stream, before any of it
    is sent again. No release sent a held file otherwise.
  - **Breaking:** `XynologBrowser.SignOutAsync` and `RemoveKbAsync` refuse
    an id the registry holds no entry of and no sign-in is stored for, with
    the `UnknownKbError` naming it that `SetActiveKbAsync` throws, changing
    nothing. A sign-in stored for an id whose entry is gone is forgotten,
    and a sign-out revokes it, as `session/registry-cases.json`'s `forgets`
    states.
- A kind of id's rule reads `\S` as the set of every code point but the
  table's white space, ECMA-262's, where it took .NET's `\S` with NEL added
  and refused a BOM apart.
- The corpus walk reads each payload as the bus reads what it receives:
  through the table, a stamp the schema does not name left out. The failure
  whose code no client knows (`failure-codes.json`, `not-invented-yet`) is
  read without its code, as every SDK's typed reader reads it and OCaml's
  walk holds, where the walk listed it as a payload the type refuses.
- **Breaking:** each error stream is typed to what it carries.
  `HttpTransport.Errors` is `IAsyncEnumerable<TransportError>`. A session's
  `Errors()` is `IAsyncEnumerable<ISessionSaid>`, a new interface that
  `SessionError` and `TransportError` implement. The mark and yield state
  units' `Failure` is `StateValue<IDelegationFailure?>`, and
  `IDelegationFailure` states its `Message`.
- **Breaking:** `Xynolog.Testing` builds no timing record of its own: a
  caller states it, as a real client and session take it.
  `TestSessionOptions(ClientTiming, TransportTiming, …)` takes both first and
  requires them, and `TestSessions.CreateTestSessionAsync` requires its
  options; `new ScriptedSessions(clientTiming, transportTiming, …)` takes
  both first. Each was the default record.
- The retry rules are read from the table as the generated `RetryRules`,
  where they were read member by member from its JSON, with a census of the
  members they read.
- A key credential's grant states its `grant_type` as the generated
  `ClientSecretFormGrantType`, as the secret's form does, where it read the
  word from `session/client-assertion-cases.json`.
- **Breaking:** a component schema whose value is a text, a number, bytes,
  a list or a map is a record of its own in `Xynolog.Types`, no longer the
  `string`, `long`, `byte[]`, `IReadOnlyList` or `IReadOnlyDictionary` it
  holds: `AccessToken`, `Binary`, `ContentFormat`, `CursorsPath`,
  `EnginesWithLimits`, `EphemeralEventId`, `HttpStatus`, `Image`, `KbDid`,
  `LastEventIds`, `PersistedEventId`, `ReplyEventId` and `RunInstance`. Each
  holds its value as `Value` (`new AccessToken(text)`, `token.Value`), is
  written and read as that value, and is validated against its schema as it
  is read. A kept value of one is held to that schema, where a `string` or a
  `long` is held only as its kind: an empty `AccessToken`, or an `HttpStatus`
  below 100, is an entry the cache never kept. A model's member of one is of
  its type: `StoredSession.Access` is an `AccessToken`,
  `ResourceRepresentation.Data` a `Binary`, and so on.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. `Claims` fails
  it at once with `job:fail`, as `Deterministic`, with "the params of a
  `<jobType>` job are not `<schema>`'s: " and the first fault as its error.
  It sends no `job:start`, hands the job to no one, and claims again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `AnnotationId` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** every request waits the timing its caller resolved. The
  generated constants of the 11 rows of `client/timing.json` whose home is
  the client or the transport (`busRequestTimeoutMs`, `invalidationWindowMs`,
  `jobSilenceMs`, `jobStatusPollMs`, `emitRetry`, `httpRequestTimeoutMs`,
  `streamOpenTimeoutMs`, `reconnectMs`, `lingerMs`, `seenEventIdsCount`,
  `lazyRemoveMs`) are gone: `new ClientTiming()` and `new TransportTiming()`
  are their one value. The record is a required argument, with no default, of
  `XynologClient` (both constructors), `HttpTransport`, `Bus`, `Issuer`,
  `ServiceToken` (both constructors), `AgentToken`,
  `Gateway.GetCurrentUserAsync`, `LauncherDiscovery.HttpDiscovery`,
  `RedirectSignIn.BeginAuthorizationAsync`, `CompleteAuthorizationAsync` and
  `DescribeConnectionAsync` (both records), `BrowserSignIn.BeginSignInAsync`
  and `CompleteSignInAsync` (both records), `XynologSession.FromKeptAsync`
  and `HttpSessionFactory` (both records, now before the optional arguments),
  and `Cache`. A session and its factory pass their transport record to the
  issuer they renew and revoke at and to the gateway they ask who a token is.
  So a caller's `httpRequestTimeoutMs` now bounds every request Protocol says
  it bounds, where these waited the table's 30 s: every issuer request
  (discovery, each grant, refresh and revocation, the device flow) of a
  session, a factory, a sign-in, a service token and an agent; a session's
  and an agent's "who a token is"; a launcher discovery read; and the
  connection description after a browser sign-in, whose client keeps the
  caller's `busRequestTimeoutMs` too. A kept session's renewal backoff steps
  from its transport record's `reconnectMs`, and a `Cache` folds
  invalidations over its client record's `invalidationWindowMs`. An issuer
  that does not answer fails naming the deadline in milliseconds. `Bus` is
  made with a `ClientTiming`, and a request given no deadline waits its
  `busRequestTimeoutMs`; `HttpTransport.RequestAsync`, a request on no bus,
  takes its deadline as a required `int`. The census refuses a default
  record built in the library outside its testing kit (`SEM009`).
- **Breaking:** `CacheState` is generated from Protocol's
  `client/types/CacheState.json` as `Xynolog.Types.CacheState<V>`, a union of
  `Pending`, `Ready` (its `Value`) and `Failed` (its `Error`, the `Exception`
  the fetch failed with), each case's members on the case, as the other SDKs
  state a generic union's. A reader matches
  `CacheState<T>.Ready { Value: var v }`, and `Cache.Get`'s value is its
  `Value`. The positional `Xynolog.CacheState<T>` is gone, and so is its
  census. It has no JSON form: no converter reads or writes it.
- **Breaking:** `JobEvent` is generated from Protocol's
  `client/types/JobEvent.json` as `Xynolog.Types.JobEvent<C>`, each case's
  members on the case, whose `Data` is what the case held: a reader matches
  `JobEvent<T>.Created { Data: var created }`. `Refused`'s `Data` is a
  `JobEventRefusedData` of its `Channel`, `Member` and `Reason`. It is read
  and written as its schema states. The positional `Xynolog.JobEvent<T>` is
  gone, and so is its census.
- **Breaking:** `Browse.ResourceRepresentationStreamAsync` and
  `HttpContentTransport.GetBinaryStreamAsync` return the generated
  `Xynolog.Types.ResourceRepresentationStream`, its `Stream` and its
  `ContentType`. `BinaryStream` is gone: the caller disposes the `Stream`,
  which closes the response it reads. A schema of a read-once stream
  (`ByteStream`) is `System.IO.Stream`, C# exporting no alias.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  as `Xynolog.Types.SearchState<R>`, a record of `required` `init`
  properties read and written as its schema states. The positional record
  `Xynolog.State.SearchState<T>` is gone. Its own census is gone.
- `Delivered` holds Protocol's Delivered's members: its `Payload`,
  `CorrelationId`, `Scope`, `UserId` and `Trace`, each absent when the frame
  carries none. It held `Received`, the frame as it came, and its `Payload`. A
  reader of the frame as it came reads the transport's frames.
- **Breaking:** `Delivered` is generated from Protocol's
  `client/types/Delivered.json` as `Xynolog.Types.Delivered<P>`, a record of
  `init` properties. `Heard<T>.Delivered` holds it as its `Frame`, where it
  held the five members itself: a reader matches `{ Frame.Payload: var p }`.
  Its `Trace` is the `TraceCarrier` its reader's work continues, null when
  the frame is delivered in none, where it was an `ActivityContext`, the
  default one when none. Its own census is gone.
- A value the live cache kept is held to the Required table as it is loaded,
  as every SDK holds it: an entry whose value has a fault as its type's
  schema states it, such as a `ResourceDescriptor` whose `description` is
  null (its schema allows only a text), is one the cache never kept, and the
  value read is the one the table reads. A kept list is held item by item. A
  kept query's value type is a shape of the protocol (a type of
  `Xynolog.Types` or a kind of id, a list of one, or a text, a boolean, an
  integer or a number), and any other is refused when the query is kept.
- The sign-in store reads each entry with `Required.TryRead<SignIn>`, held to
  the Required table's `SignIn`, as every SDK does: an entry with a fault as
  Protocol's `SignIn` states it, such as an empty access token (an
  `AccessToken` is at least one character), is no sign-in.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec.Providers` is an
  `IReadOnlyDictionary<InferenceProvider, Provider>`, and
  `ServiceTelemetryTelemetry.Sdk` is keyed by
  `ServiceTelemetryTelemetrySpansItemServicesItem`. A generated enumeration
  reads and writes itself as a property name.
- A frame's refusal is `Xynolog.Types.FrameRefusal`, the type of Protocol's
  `client/types/FrameRefusal.json`, where `Xynolog` declared a
  `FrameRefusal` record of its own. A transport delivers it as a
  `RefusedBusFrame`, `Carried` beside `ReceivedBusFrame`, that holds it as
  `Refusal`; `Heard<T>.Refused` holds it as before. A refusal is made with an
  object initializer (`new FrameRefusal { Channel = …, Member = …, Reason =
  … }`).
- What `FilesAsync`, gathering a resource's context, searching for a match,
  a session opened over a kept sign-in and a test session take for an option
  left out is generated from Protocol's `client/option-defaults.json`. The
  values are as they were.
- A schema a `$ref` names at a place within a file is one type, named where
  that place is stated, wherever it is referred to: the Archivist layout's
  trees are all `ArchivistLayoutEventStreamTree`, every error vocabulary
  whose codes state only their docs is `ErrorsCodesJob`, the SDK's telemetry
  instruments are `ServiceTelemetryTelemetryMetricsItemInstrument`, and the
  rest. The type each reference was given of its own
  (`ArchivistLayoutViewTree`, `ErrorsCodesSession`, …) is gone.
- The testing kit's `DeliveryOp` is written and read as Protocol's words for
  the steps, `"write"` and `"transition"`, as the other SDKs carry them.
- An upload is a `PutBinaryRequest` (`Xynolog.Types`), the type of
  Protocol's `client/types/PutBinaryRequest.json`, where it was the
  multipart body's `ResourceUpload`: `Yield.Resource` and
  `HttpContentTransport.PutBinaryAsync` take one. Its members are as a
  caller holds them, where `ResourceUpload`'s are the form's text:
  `EntityTypes` is a list of names, `Generator` a `OneOrMoreAgents`, and
  `IsDraft` and `ArchiveOriginal` are `bool?`.
- A resource's bytes, read whole, are a `ResourceRepresentation`
  (`Xynolog.Types`), the type of Protocol's
  `client/types/ResourceRepresentation.json`, where they were
  `Xynolog.Http.BinaryContent`: `Browse.ResourceRepresentationAsync` and
  `HttpContentTransport.GetBinaryAsync` answer one, and its bytes are its
  `Data`, where they were `Bytes`.
- **Breaking:** `Browse.Engines()` is a
  `Cached<Xynolog.Types.EnginesWithLimits>`, the type of Protocol's
  `client/types/EnginesWithLimits.json`, whose `Value` is the engines, where
  it was a `Cached<IReadOnlyList<Xynolog.EngineWithLimits>>`: an engine is a
  `Xynolog.Types.EngineWithLimits`, and its `Engine` and `Jobs` are its own,
  where they were its `Entry`'s.
- The SDK reads the refresh table, the media types, the OAuth clients, the
  sign-in store's owner-only permissions and its telemetry as their
  generated types (`ClientRefresh`, `MediaTypesRegistry`, `SessionOauth`,
  `SignInStoreOwnerOnly`, `SdkTelemetryTelemetry`), each held to its schema
  when first read, where it read their JSON by member name.
- A retry budget is `Xynolog.Types.RetryBudget`, the model of Protocol's
  `client/RetryBudget.json`, where it was `Xynolog.Http.RetryPolicy`:
  `TransportTiming.EmitRetry` is one, and `Retry.RetryWithBackoffAsync` takes
  one. It is made with an initializer
  (`new RetryBudget { Attempts = 2, InitialDelayMs = 1, MaxDelayMs = 1 }`),
  and its members are `long`.
- `RegistryStorage`'s keys and `RedirectSignIn.PendingAuthorizationKey` are
  constants generated from Protocol's `session/stored.json`, where they were
  fields read from the table when the SDK loaded.
- The version of a kept query's document is a constant generated from
  `session/stored.json` too, where it was read from the table when the SDK
  loaded; the SDK no longer embeds the table.
- A model whose JSON member was never set is refused when written, with a
  `JsonException` that names the member, as a default identifier is. It
  threw an `InvalidOperationException` from System.Text.Json.
- A schema that is a map of its own is that map, as the other SDKs alias
  it: `LastEventIds` is an `IReadOnlyDictionary<ResourceId, string>`, where
  it was a record that held the map as its `AdditionalProperties`.
- A member of one value is a type of its own, as the other SDKs hold it:
  one of text is an enumeration of one constant
  (`ExtractionDeclined.Kind` is an `ExtractionDeclinedKind`, always
  `ExtractionDeclinedKind.Declined`), and one integer or boolean a record of
  one `Value`, read and written as that value
  (`ConformanceDriverLineReady.Ready` is a
  `ConformanceDriverLineReadyReady`). The text was a `string` and its
  `const string` (`ExtractionDeclined.KindValue`), and the integer or
  boolean a `long` or `bool` a caller set; neither remains.
- A model's properties are declared in its schema's order, as the other
  SDKs hold them, where they were in the order of their names. A model is
  made by naming its properties, so no code that makes one changes. Its
  members are written in that order too, where they were written in ordinal
  order of their names.
- A union's member written in place is the union's type and its title, as
  the other SDKs name it: `JobStoredProgressEmpty`, `JobStoredResultEmpty`
  and `ResourceDescriptorContextItem`, where they were
  `JobStoredProgressObject`, `JobStoredResultObject` and
  `ResourceDescriptorContextArrayItem`.
- A union's case is named by its member's variant, as the Swift and Kotlin
  SDKs name it: a member a union names is the case of that type's name
  (`ConformanceStep.ConformanceBusFetch`, `KbEndpoint.HttpEndpoint`), text
  is `Text`, a list `List`, and an object of no named member `Empty` or
  `Object`, where each was its variant and `Case`
  (`ConformanceBusFetchCase`), a list `ArrayCase` and any other `ObjectCase`.
- A union is read as the one member that admits a value, by what each
  member's schema states (each union's `Members`), and validated against
  that member's schema alone, where it was read as the first member whose
  schema the value matched. A value that no member admits, but that one
  member names by its kind and the values it states, is refused for what is
  wrong with it as that member; one that none names is refused.
- A union every member of which is text is a `string`, as a bus event's
  `id` (`BusEventMessage.Id`) is, where it was a union (`BusEventMessageId`)
  that read every value as its first member.
- The HTTP transports name each span and their count by the SDK telemetry
  table, and the live queries each query by the refresh table, as generated
  constants (`TelemetrySpans`, `TelemetryMetrics`, `CacheQuery`) in place of
  names spelled at each call. What they report and keep is the same.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- `GetAnnotationsResponse.Motivation` is a `Motivation?`, absent or a value,
  where it was a `Stated<Motivation?>`. Protocol no longer allows it to be
  null: a null for it is refused as malformed.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- A value is validated against every keyword of its schema: `const`, `not`,
  `propertyNames` and `minProperties` among them, each keyword beside a
  `oneOf` or an `anyOf`, and those of a schema that states no `type`. A value
  is one of a `oneOf`'s variants exactly.
- `OpenResource` is `Xynolog.Types.OpenResource`, the type Protocol states, in
  place of `Xynolog.Registry.OpenResource`: it is built with an initializer,
  and its `Order` is a `long`.
- A method's options are the records Protocol states for them:
  `Browse.Resources(BrowseResourcesRequest?)`,
  `Match.Resources(search, ResourceSearchFilters?)`,
  `Match.Search(…, MatchSearchOptions?)`,
  `Gather.ResourceAsync(resourceId, GatherResourceOptions?)`,
  `Yield.CreateFromTokenAsync(CreateFromTokenOptions)`,
  `Job.Claim(ClaimOptions)` and
  `Job.PollUntilCompleteAsync(jobId, JobPollOptions?, onStatus)`, in place
  of their positional parameters. A worker's claim, stall and commit waits
  are its `ClaimOptions`, and default to Protocol's `client/timing.json`.
- What a worker says of itself and of its claims is the types Protocol
  states, in `Xynolog.Types`, where `Claims` declared its own records in
  `Xynolog`: `ClaimRefusal`, whose text is `Message`, where it was `Detail`;
  `WorkerVitals`, whose `ActiveJob` is a `WorkerActiveJob`, where it was an
  `ActiveJob`; and `HeldJobStall`, whose `HeldSince` and `LastActivityAt` are
  text, where they were `DateTimeOffset`s, and whose `ThresholdMs` is a
  `long`. Each is built with an initializer. A vitals or stall time is the
  RFC 3339 text the wire carries, to the millisecond.
- A held job keeps the `HeldJobRecord` its claim handed it, as
  `IHeldJob.Record`, and its `JobId`, `JobType`, `ResourceId`, `Params`,
  `CompletedUnits`, `UnitCursors`, `RetryCount` and `MaxRetries` are the
  record's members, read through it.
- A held job's checkpoint, failure and cancellation take the types Protocol
  states for what each one says: `CheckpointAsync(JobCheckpoint checkpoint)`,
  in place of `CheckpointAsync(completedUnits, unitCursors)`;
  `FailAsync(string error, JobFailure? failure)`, in place of
  `FailAsync(error, failureClass, completedUnits, unitCursors)`; and
  `CancelAsync(JobReached? reached)`, in place of
  `CancelAsync(completedUnits, unitCursors)`.
- A relayed frame's trace is read as a `TraceCarrier`, the type Protocol
  states, and a carrier that type does not admit is ignored whole: one with
  a `tracestate` that is not text or is empty, or with a member the type
  does not name, no longer continues its `traceparent`.
- `KbPlacement` names where a knowledge base's stack runs, in place of
  `DiscoveredKBPlacement`, `RootPlacement`, `KnowledgeBaseStatusPlacement`
  and `TargetKind`; `InferenceProvider` names an inference provider, in
  place of `EngineProvider`.
- The timing a caller may set is two records generated from Protocol's
  `client/timing.json`, `Xynolog.ClientTiming` and `Xynolog.TransportTiming`,
  each member the entry its name says and that entry's value unless set, in
  place of `Xynolog.Http.Timing`. `HttpTransport` takes a `TransportTiming`,
  and `XynologClient(transport, persistence, timing)` a `ClientTiming`. What
  makes a transport takes both, as `clientTiming` and `transportTiming`:
  `XynologClient(baseUrl, …)`, where its `timing` was, `HttpSessionFactory`
  and `XynologSession.FromKeptAsync`; and `TestSessionOptions` has
  `ClientTiming` and `TransportTiming`, in place of `Timing`. The transport's
  `HttpRequestMs` and `StreamOpenMs` are `HttpRequestTimeoutMs` and
  `StreamOpenTimeoutMs`.
- A request made with `HttpTransport.RequestAsync` with no `timeoutMs`, or on
  a `Bus` an application makes, has the table's `busRequestTimeoutMs`: a
  transport's timing states none.
- The pending sign-in is `Xynolog.Types.PendingAuthorization`, the type
  Protocol states, in place of `Xynolog.Authorization.PendingAuthorization`,
  and its issuer is `PendingAuthorizationIssuer` in place of
  `AuthorizationIssuer`: both are built with an initializer.
- `LastEventIds.AdditionalProperties` is an
  `IReadOnlyDictionary<ResourceId, string>`, keyed as Protocol keys it, in
  place of JSON values under text. A model whose other members are of a
  schema holds each as that schema's type, and each id is a key
  System.Text.Json reads and writes.
- A default the service decides is no longer sent for it (protocol#109).
  `Browse.Resources` and `Match.Resources` send no `limit` of 100 and no
  `offset` of 0, `Gather.Annotation` no `contextWindow` of 2000, and
  `Match.Search` no `useSemanticScoring` of true, when the caller leaves them
  out: the service's own default applies. Options to `Gather.Annotation` that
  state nothing are not sent.
- `SignInStore.StateDirectory` takes Protocol's `Xynolog.Types.System`, where
  it took the system's name as a string.
- The discovery types are Protocol's (protocol#126), in `Xynolog.Types`,
  where they were hand-written in `Xynolog.Discovery`: `DiscoveryState` is a
  `DiscoveryState.DiscoveryAbsent` or a `DiscoveryState.DiscoveryManaged`,
  `DiscoveryRead` is a `DiscoveryRead.DiscoveryAbsent`,
  `DiscoveryRead.DiscoveryManaged` or `DiscoveryRead.DiscoveryUnchanged`,
  each holding its `Value`, and `DiscoveryDiff` is the type of
  `client/types/DiscoveryDiff.json`, built with an initializer. `Absent`,
  `Managed` and `Unchanged` are removed, and a `DiscoveryState` is no longer
  a `DiscoveryRead`.
- `UploadProgressStarted.TotalBytes` and `UploadProgressProgress.TotalBytes`
  are a `long?`, which an initializer need not set (protocol#121): a source
  of unstated length states none. Every upload today holds its bytes whole,
  and states its total.
- The SDK takes protocol#134. `Xynolog.Errors.RequestFailureCode`, a bus or a
  transport code, and `Xynolog.Errors.DelegationFailureCode`, a job's code or
  its request's, are generated: each a value of the code's text, read and
  written as it, and made from a code of each of its vocabularies
  (`RequestFailureCode.OfBusRequest`, `DelegationFailureCode.OfJob`, …) or
  read from any of them (`Parse`, `TryParse`). `BusRequestError` and
  `TransportError` are each an `IRequestFailure`, whose `RequestFailureCode`
  is the error's code as one; they and `JobError` are each an
  `IDelegationFailure`, whose `DelegationFailureCode` is the code a delegated
  job's follower ends with. `BrowsePanelOpenEvent` states `AnchorRect`. Six
  changes are breaking:
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at the next poll only when the failure's code is one retry/rules.json's
    `follow` rule names (`bus.timeout`, `bus.peer-unavailable`,
    `rate-limited`, `unavailable`). Any other ends `Mark.Delegate`'s and
    `Yield.Delegate`'s `Delegation` with that `BusRequestError` or
    `TransportError`, where every such failure was asked again. The job is
    not cancelled.
  - **Breaking:** `XynologError` no longer declares `Code`. Each error that
    carries a code of `errors/codes.json` declares its own and is an
    `ICodedError`: `BusRequestError`, `TransportError`, `JobError`,
    `SessionError`, `SignInError`, `IdentityUnverifiableError` and
    `SpanRefusedError`. A caller's mistake is a `XynologError` with no code.
    Read a code from a `XynologError` as an `ICodedError`, or match the error
    by its type.
  - **Breaking:** `BusRequestError` and `TransportError` are made only of a
    code of their own vocabulary, and throw `ArgumentOutOfRangeException` for
    any other.
  - **Breaking:** `XynologBrowser.SetActiveKbAsync` and `SignInAsync` refuse
    an id the registry holds no knowledge base of with
    `Xynolog.Errors.UnknownKbError`, a `XynologError` with no code that names
    it (`KbId`), where they threw `ArgumentException`. Nothing the registry
    holds or keeps changes.
  - **Breaking:** `BrowseFilesResponse`, which stated what
    `BrowseDirectoryResultResponse` states, is gone from Protocol and from
    `Xynolog.Types`. `Browse.FilesAsync` gives the latter, as it did.
  - **Breaking:** an upload's bytes are a `Xynolog.Types.ByteSource`, which is
    generated, and of either of two kinds (protocol#136): a closed record of
    `ByteSource.Held(FileInfo File)`, a file the host holds, and
    `ByteSource.Produced(Func<Stream> Open, long? Length)`, a function that
    opens them afresh as a `Stream` and their length, stated when it is
    known. `ByteSources.ByteSourceOf` makes a `Produced` of bytes held whole.
    `PutBinaryRequest.File` is one, where it was a `byte[]`, so
    `Yield.Resource` and `HttpContentTransport.PutBinaryAsync` take no
    bytes. Each sending of an upload, the one sent again after no answer or a
    renewed credential included, opens its source once, before the sending
    is made, and disposes what it opened, however the sending ends. A held
    file is opened for reading as the upload begins, and states the size of
    that opening, a link's being the size of the file it leads to: the first
    sending reads that opening, and a later sending that opens the file at
    another size fails the upload before it is sent again. A held file that
    cannot be opened ends the upload before it is sent, its `Started` stating
    no `TotalBytes` and its `content.put` no `content.size_bytes`. A source
    that states no length is sent with no `Content-Length`, its
    `UploadProgress` states no
    `TotalBytes`, and `content.put` records no `content.size_bytes`. An
    upload sent again reports no less than it last did, and an empty one
    reports 0 bytes sent. A source that cannot be opened or read, or that
    gives other than the length it states, ends the upload with a
    `TransportError` of code `error` holding the source's own exception as
    its `InnerException`, reported on `Errors()` and not sent again; a
    failure of the network is still sent once more and then `unavailable`. A
    source whose release fails changes nothing of how the upload ends; the
    failure is reported on `Errors()` as a `TransportError` of code `error`.
    `PutBinaryRequest` is no longer read or written as JSON.
- A test cancels an upload while its connection is stalled, a gateway on a
  socket having read the request's head and 64 KiB of a 32 MiB body and
  nothing more, and holds that the upload releases its source's opening
  within 5 s while the gateway still holds the connection.
- The clock cases play on one thread, as the state cases do, and a settle
  ends once nothing the case made ready is left to run. It ended after 20 ms
  of wall-clock time in which no timer changed, so on a loaded machine a pass
  could move the clock before the SDK set its next timer, and a case failed
  with a count one short (`invalidationWindow`, `jobPollTimeout`, an agent's
  sign-in). Their gateway ends a request nobody answers on the case's thread.
- The bus log writes its lines in the form every Xynolog SDK writes,
  `service-telemetry/log-lines.json`'s `bus`: the table's `line` as the head
  (`[bus EMIT] beckon:focus`), its op the generated `BusOp`; then each of the
  table's `parts`, in its order and cut to its `characters`, where there is
  one: the frame's scope, its correlation id and the active trace's id; then
  the payload, as it showed it. A line was its op, its channel and its
  payload. It writes a `PUT` line for an upload and a `GET` line for each read
  of content, on the channel `content`, and a frame a connection a handoff
  retired delivers, read for `lingerMs` after its replacement opened, is
  written as received and then once more as `LINGER` with the table's
  `lingerNote`. Each line is written before the span of what it says starts.
- **Breaking:** a value is held to a schema's `pattern` as ECMA-262 reads it,
  by code point, as the other eight SDKs hold it. `\s` and `\S` are
  ECMA-262's white space, so a text of U+00A0, U+2028, U+3000 or U+FEFF alone
  is refused where a pattern asks for a non-blank character, and U+0085 is
  not white space; `.` matches no U+000D, U+2028 or U+2029; and `$` ends the
  text, so `abc\n` is refused by `^[a-z]+$`. Each pattern is compiled once,
  with `RegexOptions.NonBacktracking`, which matches in time linear in the
  text: the 1 s timeout each match had, which a starved machine could exceed
  while reading Protocol's tables, is gone.
- A state, clock or worker case fails as hung once nothing is left on its
  queue before it ends, since only work posted from another thread, which
  fails the case, could wake it. It failed after 25 s of wall-clock time,
  which on a loaded machine the first case spent reading Protocol's tables.
- The test of an upload cancelled while its connection is stalled waits on
  the gateway's stall, not on its source going quiet, and holds no bound on
  what the source gave: how much the HTTP stack takes before it blocks is
  the host's.
- A frame that carried no trace is delivered in the trace of the `bus.recv`
  span it was received in when the installed tracer records that span, as
  Protocol's `Delivered.trace` states it: `ReceivedBusFrame.Trace` is that
  span's context and `Delivered<T>.Trace` its `traceparent`, sampled, where
  each was none. With no tracer listening, or a sampler that drops the span
  (an activity begun but not `Recorded`), it is still delivered in none, and
  the dropped span's ids are handed on to nothing. The client's bus, which
  bridges the frame, keeps its trace.
- **Breaking:** a frame emitted on the client's own bus (`EventBus.Emit`, and
  so every local signal: `Beckon.Sparkle`, `Bind.Initiate` and the rest)
  carries no trace, as in the other SDKs: its `ReceivedBusFrame.Trace` is the
  default context and a typed read's `Trace` is null. It was the activity it
  was emitted in. A frame from the wire, which the bus bridges, keeps the
  trace its transport delivered it in.
- The corpus walk and the conformance-case round trip hold each number
  written back to the text it was read as, the form the corpus states every
  number in: `0.5` read is `0.5` written. They compared a number with a
  fraction by value.
- A NaN or an infinity in a `number` member is refused, as RFC 8785 refuses
  to write one, by the one converter every model writes its numbers through:
  an emit, a request and a local signal (`EventBus.Emit`) each throw a
  `JsonException` saying it is no JSON number, as for any payload that does
  not encode, and send nothing. It was System.Text.Json's
  `ArgumentException`. A test holds the refusal for a NaN and each infinity.
- A model is held to the Required table, the one every SDK reads by, where
  it was held to a JSON Schema validator of the SDK's own beside it. A model
  of a component schema read through `System.Text.Json` refuses what the
  table refuses, naming its first fault as every SDK names it ("a
  ResourceDescriptor where its `@id` is malformed"). A model made in place
  is held as part of the component it is read in; read alone, it still
  refuses a member that is not its constant. A model is written as it is
  built, as the other SDKs write theirs, and a required member left unset
  is still refused. The SDK no longer carries a JSON Schema of every type
  it models.

### Removed

- `Timing.EmitTimeoutMs`, `JobClaimTimeoutMs`, `HeldJobStallMs`,
  `HeldJobStallCheckMs` and `MarkCommitTimeoutMs`: an emit has the table's
  `emitTimeoutMs`, and a worker sets the other four in its `ClaimOptions`.
- `Xynolog.Types.Stated<T>` is removed. No member of Protocol is both optional
  and nullable, so a model's optional member is a nullable type, absent when
  null.

### Fixed

- `Xynolog.Testing.FaultyTransport` relays each frame emitted through it as
  the gateway does, before any reply: to every open stream that names its
  channel (on its scope, for a scoped one), in the trace the request's
  `traceparent` and `tracestate` headers name, written in its payload's
  trace field. A request the schedule rejects is relayed to nobody. It
  relayed only replies, so a client tested over it never heard what it
  emitted on a channel its stream names, as it does over a gateway and over
  the other seven SDKs' test transports.
- On .NET 11, a held file that opens and is not a regular file, a character
  device or a FIFO among them, ends the upload before it is sent, with no
  cause: "could not be opened: it is not a regular file", as in the other
  eight SDKs. .NET 11 reads a file's kind from its handle
  (`SafeFileHandle.Type`); .NET 10 reads none, so there a held directory is
  still refused as it opens and any other kind is sent.
- `MarkStateUnit` and `YieldStateUnit` end a delegated job's display however
  its follower ends. A follower that threw an error that is no
  `IDelegationFailure` cleared the job's id and its busy state but left its
  progress, and the mark unit its progress motivation, shown as a cancelled
  job's is. They are now cleared as a failed job's are, and `Failure` stays
  null.
- An event that carries an annotation a resource's live annotation list lacks
  adds it at the list's end and grows the list's `total` by one, as
  `client/refresh.json` says; the total stayed the gateway's count. One that
  carries an annotation the list holds replaces it and keeps the total.
- `XynologBrowser.RemoveKbAsync` revokes the sign-in it forgets at its
  issuer, in the background and as a best effort, as `SignOutAsync` does;
  it revoked none.
- A session's ask of who its token is that got no answer, its connection
  failed or closed before any response, is sent once more after
  `requestRetryPauseMs`, as every read is; it was sent once. An answer, a
  503 among them, is not asked again, and an agent's naming request is still
  sent once.
- A job whose `job:claimed` reply carried no trace has a trace of its own,
  begun as the reply is read: `IHeldJob.Trace` states it, and the failure the
  SDK sends for params not the job's type's, a stop's failure and every
  lifecycle message the job sends are in it. They were sent under no trace.
  It is the trace the reply's `bus.recv:job:claimed` span begins when the
  tracer the process installed records that span; with nothing listening, or
  a sampler that drops the span, it is a trace not recorded (`-00`), its ids
  drawn from a cryptographic source, never the dropped span's. A held job's
  lifecycle message sent from code in another trace, or in none, is sent in
  the job's trace.
- A frame that carried no trace is received in a `bus.recv` span begun in no
  other trace, the root of its own; it continued whatever trace the stream's
  reader was in.

## 0.8.1

### Added

- The package targets .NET 10, the LTS release, as well as .NET 11.
- A symbols package (`.snupkg`) beside the package, with Source Link to the
  release's commit, so a debugger steps into the SDK's source.
- nuget.org shows the package's license (Apache-2.0), project and repository
  URLs and tags.
- The package ships XML documentation (`lib/<tfm>/Xynolog.xml`), so
  IntelliSense and NuGet show a summary for every hand-written public member;
  a missing or malformed doc comment fails the build.

### Changed

- The README is NuGet's page for the package: it says what the SDK is, how to
  install it with `dotnet add package` and take releases up to the next
  minor, and then shows a first program, connecting to a knowledge base and
  asking its name, before signing in and the eight verbs. How the SDK itself
  is built and verified moves to CONTRIBUTING.md, which the README's last
  line links to.
- The README links to the repository's files at the release's tag, so its
  links resolve on NuGet and show the files as of the release.
- The README's coverage badge reads the package: `make test-csharp` writes
  the suite's coverage as lcov, and CI uploads it to Codecov.

### Fixed

- A request its gateway refused is sent again with the token its renewal
  gave, or the one it was first sent with. It was sent with whatever token
  the transport held by then, which was none once the session had withdrawn
  its token in between.
- A browser closes a session only once its check of what is open in the
  knowledge base has stopped. A check still under way sent through the
  closed session, and the browser's disposal threw
  `ObjectDisposedException`.
