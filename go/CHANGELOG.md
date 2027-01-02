# Changelog

The changes to the Xynolog SDK for Go, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `api.Representation`, its `Checksum` is a `string`, where it was a
  `*string`.
- **Breaking:** `servicetables.ArchivistLayout` states every kind of file there
  is in a knowledge base's folder, as `Files`: where it is, how it is written,
  the schema it keeps to, and who writes it (protocol#343). Its project file
  and the files that had a table of their own, `ChosenFiles`, are among them. A
  log's place is its `Directory`, where it was its `Path`, and `StackDirectory`
  is where the stack's documents are. What the Archivist makes again from the
  record is a table of its own, `servicetables.ArchivistDerived`.
- **Breaking:** of the functions of `servicetexts`,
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
  rules (protocol#351). `servicetables.StewardRules` has `Definitions`: each
  word that is defined, and each way for it to be so.
  `servicetables.StewardWords` has `Facts`, the words that need code of their
  own, where it had `Predicates`. A part of a rule is a `api.StewardRulePart`,
  whose word is any there is.
- Seventeen more tests that waited for set times on the wall clock, which a
  loaded host could outlast, run on testing/synctest's clock: of live queries,
  the cache and its refreshes, the client's surface, a session's start, a
  refused reply and a transport that carries nothing. The waits they share
  panic outside a bubble. The test of a cache closed during a save stays on the
  wall clock: `Close` waits for the save on a mutex, which a bubble does not
  count as blocked.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `api.ErrorData`, `MayStillRun` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun. A request of an exclusive `control.Method`
  waits for its turn, and holds the other exclusive requests off while it has
  it. One that has given its turn up goes on beside the next.

## 0.8.5

### Added

- `api.ResourceOrigin` and `api.OriginLearned` (Protocol c307272,
  protocol#267): the `Address` a resource came from, an absolute URI, and how
  that address was `Learned`: `given`, `read` or `stated`. An upload states one
  as `api.PutBinaryRequest`'s `OriginatedFrom`, and its form carries it as JSON
  text, in one field, `originatedFrom`. An upload that states none sends no
  such field. `api.YieldCreateCommand` and `api.ResourceCreatedPayload` have
  the member too.
- The sdk conformance driver's `put` takes `originatedFrom`, an
  `api.ResourceOrigin`, for Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `Job.Create` asks for a job, an `api.JobDescription`, and answers with the
  job, which its caller need not follow. `Job.Take` takes one that waits, and
  `Job.Complete` and `Job.Release` end the attempt of whoever holds it. Each is
  answered with whether it was `Accepted` and the `Job` as it stands, so
  somebody who comes too late is told who has it, and nothing fails.
- `Job.Workers`: the accounts whose programs take jobs, and what each of their
  workers accepts. `Browse.Profiles`: everybody a knowledge base knows by name,
  or those of some DIDs, for whoever is to ask somebody by name.
- `Mark.Delegate`, `Yield.Delegate` and `Yield.DelegateAnchoredText` take
  `askedOf`, whom the job is asked of, nil for anybody.
- `Worker`: one of the things a program runs that take jobs, with the id it was
  made with, what it `Accepts`, and its `Engine` and `Limits` where it has them.
  A program makes each once, with `NewWorker`, when it starts, and gives it to
  `Job.Claim` of whatever client it has. So the job in hand, and an end that was
  not answered, outlive a client that is replaced. A client tells the queue which
  workers it runs before any of them claims, and again when that changes, and
  ends what a killed run of the program left.
- A held job is given back with `Release`, with the units it reached: it waits
  for somebody again, and no try is spent.
- What was made for a job, by the record and by nobody's word: the `Made` of an
  `api.Job` that ended, an `api.JobMade`, which counts the annotations or names
  the resource or the text.
- `JobDescription`: what a job asks for, read from the job, as a `JobRequest`.
- A resource's scope carries the recorded cancellation of a job,
  `bus.JobCancelled`, whose event is an `api.JobCancelledPayload`
  (protocol#273), and that a job was given back, `bus.JobReleased`, whose event
  is an `api.JobReleasedPayload` (protocol#328).
- `state.JobsStateUnit`: every job of a knowledge base, or of one of its
  resources, as one `api.JobsState` a program reads and watches: this client's
  own and everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each
  change as the dispatcher announces it.
- `Job.List`: one page of the jobs a knowledge base's queue has, or of one
  resource's, oldest first, the ended among them (protocol#274 and
  protocol#290). Its `api.JobListRequest` states a `Limit`, 1 to 200, and the
  place the page begins `After`: the `Next` of the page before. A page with no
  `Next` is the last.
- `Job.Announce`: every `job:announce`, a job as the queue has it after a
  change, or the id of one the queue has let go of (protocol#290).
- A job's `Metadata` has a `Revision`, which each change of the job raises, and
  the `Params` of a job of one annotation name it, as `AnnotationId`
  (protocol#290).
- Who asked for a stop, and when: the `CancelRequested` of an `api.JobRunning`
  and of a job that ended after it was asked for, an `api.JobStopRequested`
  (protocol#273, protocol#276 and protocol#328).
- `api.SpecificResource` has a `Selector`: the passage of its source it names,
  as a generation's citation states it (protocol#271).
- `servicetables.WorkerGenerationChoices`: the tasks and the structures a
  generation can be asked for, each with the label a client offers it by
  (protocol#272).
- A resource can hold several files (protocol#277), such as a picture and the
  drawing it was made from. An upload brings the further ones with it, as the
  `Representations` of an `api.PutBinaryRequest`; `Yield.Representation`, and
  the content transport's `PutRepresentation`, add one to a resource there is,
  and give the `api.Representation` it is held as. An upload of several files is
  one upload: one `Idempotency-Key`, one count of the bytes sent, and every
  source opened again when it is sent again.
- A read takes a `checksum`, and gives the representation that has it:
  `Browse.ResourceRepresentation`, `Browse.ResourceRepresentationStream`, and
  the content transport's `GetBinary` and `GetBinaryStream`. Nil reads the
  resource's display.
- The media type `application/vnd.apple.drawing`, among `mediatypes`.
- `xynologtest.InMemoryContent` holds a resource's further files, and reads
  each by its checksum. A file added to a resource it holds nothing of is
  `not-found`. An `xynologtest.ContentCall` states the `Checksum` a read named
  and the file that was `Added`.
- The sdk conformance driver's `put` and `upload` commands take
  `representations`, a resource's further files, for Protocol's
  `sdk/wire/content-upload-representations` and
  `sdk/wire/upload-representations-progress`.
- `api.ServiceStatus` has a `Container`, an `api.ServiceContainer`: the
  container a service runs in, by its name, the image it was started from, the
  most memory it may use and when it was started (protocol#281).
- `servicetexts` gains a function for each answer the Archivist gives a file
  added to a resource, such as `ArchivistMessagesHttpRepresentationPlaceTaken`,
  and for its refusal of new content sent to another place than the display's
  (protocol#277).
- `api.Instrument` (protocol#279): one thing an act was done with, such as a
  model, a text extractor, an application or a pen. It has a `Name`, and may
  have a `Provider`, a `Version` and `Settings`: numbers, texts, and true or
  false, under names of the writer's choosing. It is the caller's own word,
  which the knowledge base records beside who acted, and never checks. An
  `api.Annotation`, an `api.ResourceDescriptor` and an `api.Representation`
  have the `Instrument` of the act that made them, and an
  `api.StoredEventResponse` its own.
- The calls that record something take an `instrument`, last, nil for none:
  `Frame.AddEntityType`, `Frame.AddEntityTypes`, `Frame.AddTagSchema`,
  `Mark.Annotation`, `Mark.Delete`, `Mark.Archive`, `Mark.Unarchive`,
  `Mark.UpdateEntityTypes` and `Bind.Body`, and a held job's `Commit`,
  `Complete`, `Fail` and `Release`. An upload states one as `api.PutBinaryRequest`'s
  `Instrument`, each further file its own as `api.PutRepresentationRequest`'s,
  and a clone as `api.CreateFromTokenOptions`'. Each call says its own, and
  none is kept for the next. A failure the SDK says of itself carries none.
- The sdk conformance driver's `put` and `upload` commands take an
  `instrument`, and so does each of their `representations`. The worker
  conformance driver's `commit`, `complete`, `fail` and `release` take one.
- `api.PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind
  of id of its own, which `api.ParsePrincipalDid` makes.
- `api.ArchivistStreamName` (protocol#296): what a log of a knowledge base's
  record is called: `resources/` and a resource's id, `vocabulary`, or
  `principals/` and the DID of a person or an agent. The Archivist's routes
  gain those that read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- `servicetexts` gains a function for the Archivist's refusal to start over an
  event file that is in no log, `ArchivistMessagesBootMisplacedEvents`, and
  those for what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `api.ConformanceStepBackendBackend` gains
  `ConformanceStepBackendBackendAdded`.
- `servicetexts` gains a function for the path of a directory that the
  Archivist's storage cannot flush, which the Archivist logs when it starts,
  `ArchivistMessagesLoggedDirectoryNotFlushedFieldsDirectory` (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `Yield.Message` uploads one as a turn, `Yield.Turn` makes a
  resource the knowledge base has a turn, and `Mark.NameConversation` names the
  conversation. Their ids are kinds of their own, `api.ConversationId`,
  `api.TurnId`, `api.RunId` and `api.CallId`, and the caller makes them.
- `Client.Conversation`, a `ConversationNamespace`: what is recorded of a model
  run over a conversation (protocol#303). `StartRun` says what the model is
  given and shown, `CallTools` each tool it calls, with its arguments, an
  `api.ToolArguments` of any JSON, `ReturnTool` what came of one, and `EndRun`
  that the run ended with no answer. `Yield.GivenText` keeps a text a model is
  given, its instructions or the definitions of its tools: the same text is one
  resource.
- `Browse.Conversations`, `Browse.Conversation` and `Browse.ConversationRun`:
  live queries of the conversations a knowledge base has, of one, as an
  `api.Conversation`, and of one run over it, as an `api.ConversationRunDetail`
  (protocol#303). They are asked again when a turn is added, a conversation is
  named, and a run starts or ends.
- `api.ResourceDescriptor` and `api.ResourceCreatedPayload` have a `MadeAs`,
  which says that a resource was made as a `message`, as `instructions` or as
  `tool-definitions`, and `Browse.Resources` takes `MadeForConversation`, which
  admits those alone, or none of them (protocol#303).
- A `GatewayRoute` says whether an operation takes an `Idempotency-Key`, as
  `Keyed`. `GivenTextFormat` is the media type of each text a model is given.
- `xynologtest.InMemoryContent` keeps a message and a given text as resources,
  and gives a conversation and a run as `SeedConversation` and
  `SeedConversationRun` stored them. An `xynologtest.ContentCall` states the
  `Message` or the `GivenText` that was put, and the `Conversation`, the `Turn`
  and the `Run` a call named.
- The sdk conformance drivers take `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observe the three queries.
- `bus.ChannelFacts`: every channel's `bus.Facts`, by its name. A channel's
  facts are what its payload is (`Shape`, a `bus.ChannelShape`), the schema a
  payload emitted on it is validated against (`Validate`), its `Kind`,
  `Audience` and `Effect`, whether it never crosses the wire (`InProcess`), who
  may emit it (`MayEmit`), whether its emitter may say what they did it with
  (`Instrument`), how it is delivered (`Delivery`), and the stamps its payload's
  schema declares (`Stamps`). An event of the record's `Shape`, a
  `bus.ChannelShapeStoredEvent`, gives its `bus.RecordStream`: what the stream
  it is in is of (`Kind`), and the member of the event that says which one
  (`NamedBy`). A pointer is nil where a fact is absent.
- `bus.Sendable`: a channel somebody may emit, which `Emit` takes.
- `bus.MarkCommit`, `bus.WeaveApplied` and `bus.BusResumeGap` say what the bus
  registry says of them.
- `Yield.AnchoredText`, and the content transport's `PutAnchoredText`: the text
  of a file whose bytes are not its text, such as a PDF, with the place of each
  word, added as one of its resource's files (protocol#307). An
  `api.PutAnchoredTextRequest` says which bytes it was read from, as
  `ContentChecksum`, and, where those have a text already, which one it
  `Replaces`. An `api.Representation` has a `ContentChecksum`, which says of an
  anchored text what it was read from.
- `Yield.DelegateAnchoredText`: asks a worker to read a file for its text, and
  follows the job (protocol#308). Its result, an `api.AnchoredTextJobDone`, says
  what became of the text.
- `UnpackAnchoredText`: the text and the place of each word that such a file
  holds, or the decline that says why there is none.
- `annotations.TextUnder`: the text under a rectangle on a page, for the quote of
  an annotation drawn there. It refuses a text with an item outside it, as
  `AnnotationOfSpan` does.
- `annotations.PdfFragment` and `annotations.PdfRectangle`: the
  `FragmentSelector` that holds a rectangle on a page of a PDF, and the rectangle
  one holds, or false (protocol#329). A rectangle that no reader would find is an
  error.
- `xynologtest.InMemoryContent` takes an anchored text, records what it was
  given as a call's `AnchoredText`, and refuses one as a knowledge base does. Its
  `Representations` gives what a resource holds, for a test to answer the
  resource's description with. Its `SeedAnchoredText` says what a read of the
  resource's anchored text gives.
- `bus.JobAsk`, by which a service has the queue hold a job that a rule asks for,
  and `api.JobRule`, the rule: a job's `Metadata` and the events of its attempts
  name it where nobody asked for the job (protocol#311). `servicetables` gains
  what the service that asks goes by: `StewardFollowed`, `StewardRules` and
  `StewardWords`.
- `servicetexts` gains a function for each refusal of an anchored text, such as
  `ArchivistMessagesHttpRepresentationTextReplaced`, and for what a worker says
  of a file it reads.
- A `mediatypes.Row` says how an annotation is anchored in the type, its
  `Anchoring` (protocol#307).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods, for the workers of a
  machine (protocol#295). `control.WorkersList`, `control.WorkersAdd`,
  `control.WorkersRemove`, `control.WorkersGive` and `control.WorkersWithdraw`
  are for the workers this machine runs: each is an `api.MachineWorker`, which
  can be added, removed, and switched on or off for one knowledge base.
  `control.IdentityWorkersList`, `control.IdentityWorkersGrant` and
  `control.IdentityWorkersRevoke` are for the workers that other people run and
  one knowledge base lets in, each an `api.IdentityWorker`.
- `api.StackStartParams`, `api.StackStopParams` and `api.LogsFollowParams` take
  a `Worker`, the name of the one worker that is meant. `api.ServiceStatus` and
  `api.LogRecord` have it too, for a worker's row and a worker's line
  (protocol#295).
- `api.WorkerPool` states the `Workers` a machine provides beside those of its
  knowledge bases, each with the engine of each kind of job, as
  `api.JobEngines` has them (protocol#295).
- The control API's codes `control.unknown-worker` and
  `control.worker-name-taken` (protocol#295).
- `api.RepresentationNotAcceptable`: a 406's body, which says why a resource has
  nothing of the media type asked for (protocol#339).

### Changed

- **Breaking:** a knowledge base's folder is called `.xyno`.
  `servicetables.ArchivistLayout` names it, as `Folder`, and says where its
  project file and its stack's documents are, as `ProjectFile` and `Stack`.
  `servicetexts.ArchivistLayoutStackInference` gives the place of an Inference
  document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `servicetexts.ArchivistLayoutStreamsResourcePath` and
  `servicetexts.ArchivistLayoutChosenFilesAnchoredTextPath` give the paths.
- **Breaking:** a `FrameHub` hands each reply to the request that awaits it:
  `NewFrameHub` takes the `ReplyRouter`, whose `Route` and `RouteRefusal` are
  gone. A transport of a program's own, or a test double of one, gives what it
  receives to its hub alone.
- **Breaking:** the package `protocoldata` is gone from the module: only tests
  read Protocol's printed tree. The tests of Xynolog's own repositories read it
  through a module of its own, `github.com/xynolog/sdk/go/protocoldata`, which
  has no releases. No package of the SDK imports it, and a program that uses
  the SDK compiles none of it. The SDK's `go.mod` names it by a commit, since
  the SDK's own tests read it, so your `go mod tidy` fetches it and writes its
  sums to your `go.sum`. The types of the tables the SDK carries stay.
- **Breaking:** Protocol c307272 (protocol#267): the `OriginatedFrom` of an
  `api.ResourceDescriptor` and of an `api.ScoredResource` is an
  `*api.ResourceOrigin`, where it was a `*string` that no released service
  wrote. A reader built on an SDK of 0.8.4 or earlier refuses a reply that
  holds one.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `Job.Status` gives an `api.Job`, where it gave an `api.JobStatusResponse`,
  which is gone. `Member` reads it as the state it is in, such as an
  `api.JobComplete`. Its id, type, requester and creation time are in its
  `Metadata`, and its `Params` are there too. A dispatcher that answers the old
  shape is refused: a follower that asks one for a job's status ends with
  `error`. `Job.Cancel`, which takes an `instrument`, answers with an
  `api.JobReply` (protocol#328).
- **Breaking:** an `api.YieldJobDone` states its `Citations`, those made, and
  its `CitationsDropped`, those the model wrote that were not (protocol#271). A
  worker that completes a `yield` job states both, and a completion without
  them is refused.
- **Breaking:** the interface `JobNamespace` has `Announce`, `Create`, `List`,
  `Release`, `Take` and `Workers`, and a `Complete` that ends a job, and
  `BrowseNamespace` has `Profiles`, which a type of a caller's own that
  implements one must have too.
- **Breaking:** a representation's `Rel` says only what it is for
  (protocol#277): `display`, what a client shows, which every resource has one
  of, `source`, what the display was made from, `thumbnail`, `preview`,
  `optimized`, `anchored-text` or `other`. `original` and `derived` are gone.
  `PrimaryRepresentation` and `PrimaryMediaType` give the display, wherever it
  is listed, and nothing of a resource that lists none, where they gave the
  first listed. An SDK at this version reads no `original` a service still
  sends, and an SDK of 0.8.4 or earlier refuses every resource whose display
  says `display`.
- **Breaking:** the `Memory` of a stack document's `api.ResourcesLimits` is an
  `api.MemoryLimit`, where it was a `string` (protocol#281).
- **Breaking:** the interface `ContentTransport` has `PutRepresentation`, and
  its `GetBinary` and `GetBinaryStream` take a `checksum`, nil for the
  resource's display. The interface `YieldNamespace` has `Representation`, and
  `BrowseNamespace`'s `ResourceRepresentation` and
  `ResourceRepresentationStream` take a `checksum` too. A type of a caller's
  own that implements one must follow, and every caller of a read states it.
- **Breaking:** an upload in flight is an `Upload[T]`, of what the gateway
  answers it with: an `api.CreateResourceResponse` or an
  `api.AddRepresentationResponse`. `NewUpload` takes how the resource an
  upload is of is found in its answer, and `UploadSourceFailed` the method and
  path of the upload whose source failed.
- An upload's form states its fields before its files, where some came after.
- An upload of a file whose `Format` holds a line break fails under the code
  `error` before any of it is sent, where the rest of the format headed the
  file's part as a line of its own.
- The live queries that show resources, `Browse.Resource`, `Browse.Resources`
  and `Match.Resources`, ask again on `yield:representation-added` and
  `yield:representation-removed`: when a file is added to a resource or removed
  from it.
- **Breaking:** a `Delegation` gives the job itself, and is of no type
  parameter (protocol#328): `Events` gives an `api.Job` each time the queue has
  changed it, as it was asked for first, and `Wait` the `api.JobComplete`. It
  gave an `api.JobEvent` for each frame a worker sent. A job that waits again
  after a failure is given as that, with its `LastAttempt`, and a job that
  failed or was cancelled is given before the follower fails with it. A follower
  gives up on no job by itself: whoever has it may be a person. So
  `Yield.Delegate` takes no stall deadline.
- **Breaking:** `Job.Claim` takes a `*Worker`, and an `api.ClaimOptions` holds
  waits alone, so it is nil or states some. It took what the worker accepts
  (protocol#328).
- **Breaking:** a held job has no `Start`: claiming it is what starts it. Its
  `Complete` and `Fail` return an `api.JobReply` once the queue has answered,
  and say the end again until it does, where they returned once it was sent. A
  held job has no `Cancel`: asked to stop, it says `Release`. Its `AnnotationId`
  is gone, its `Attempt` is an `api.JobAttempt`, and `Cancelled` turns true as
  well when the queue no longer has the job held in this attempt (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it (protocol#328).
- **Breaking:** an `api.MarkJobDone` states what was `Found` and not what was
  persisted, and an `api.YieldJobDone` names no resource: the job's `Made` says
  what the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and its `Instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `Attempt` beside the `JobId` (protocol#328).
- **Breaking:** `Mark.Annotation` takes an `api.MarkAnnotationRequest`, which has
  what an `api.CreateAnnotationRequest` has, and the `JobId` and the `Attempt` of
  the job the annotation is for, where it is for one (protocol#332).
- **Breaking:** a `state.MarkStateUnit` and a `state.YieldStateUnit` hold the
  `Job` as it stands, which `DismissJob` lets go of, in place of its id, its
  progress and its outcome, and `RequestDelegate` and `Generate` take `askedOf`
  (protocol#328). A unit asks for each job as it is told to, and waits for no
  answer to the one before.
- **Breaking:** an `api.BusRequestErrorCode` may be
  `api.BusRequestErrorCodeNotRegistered`, of a claim by a worker the queue was
  not told of, and there is no `api.BusRequestErrorCodeUnauthorized`: no account
  is refused a claim for what it is (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** an `api.EngineEntry` and an `api.EngineWithLimits` have no
  `Jobs`: `Job.Workers` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- **Breaking:** a held job sends a batch again when the record's answer is lost
  (protocol#302), for up to twice `MarkCommitTimeoutMs`, where it asked the
  record whether the batch's last annotation was there. The record's refusal
  fails the commit at once. An `api.ClaimOptions` states how long it waits to
  send the batch again after any failure but a timeout, which is followed at
  once, as `MarkCommitAgainMs`. `api.DurabilityEvidence` is
  gone, and the `Durability` of a completion and of a failure with it, and
  `JobCommitChannels` names the replies of `mark:commit` alone: a worker that
  asks for an annotation names `browse:annotation-requested`'s itself.
- A `mark:commit-ok` that cannot be read establishes no commit, where any did.
  The batch is sent again, once.
- `Complete`, `Fail`, `Release` and `Claims.Close` end a commit that waits for
  the record, which fails as `bus.closed`, where it went on waiting.
- Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`, which
  `api.SupportedMediaType` gains as `api.SupportedMediaTypeAudioMp4`.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `api.MarkArchiveCommand` has no `StorageUri` and no `KeepFile`,
  and `api.MarkUnarchiveCommand` has no `StorageUri`. `Mark.Archive` and
  `Mark.Unarchive` never sent one. The service text
  `ArchivistMessagesRefusalsUnarchiveWithoutFile` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `Yield.Resource` and `Yield.CreateFromToken` fail for such a place, and a
  generation that names one fails once its content is made. `servicetexts` gains
  the words of the refusal, `ArchivistMessagesRefusalsStorageUriHidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `RequestHeaderRange`, `RequestHeaderIfRange`, `ResponseHeaderAcceptRanges`,
  `ResponseHeaderContentLength` and `ResponseHeaderContentRange` name its
  headers, and `servicetexts` gains the words of the refusal,
  `ArchivistMessagesHttpContentRangeNotSatisfiable`.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `annotations.OfSpan` and `annotations.OfResource`, which
  `AnnotationOfSpan` and `AnnotationOfResource` build from, have no
  `Generator`, nor do `api.PutBinaryRequest` and `api.YieldCreateCommand`. An
  annotation that states a `Creator`, a `Generator`, a `WasAttributedTo` or an
  `Instrument` of its own is refused. What a generator's `Provider`, `Model`
  and `Parameters` said, an `api.Instrument` says in its `Provider`, `Name` and
  `Settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `api.AgentSoftware` has no `Provider`, `Model` or `Parameters`, and
  `api.AgentPerson` no `Nickname`, `Email`, `EmailSha1` or `Homepage`; neither
  has `AdditionalProperties`. `api.AgentOrganization` is gone. An agent's `Id`
  is required. The `Generator` of an `api.Annotation`, an
  `api.ResourceDescriptor` and an `api.ResourceCreatedPayload` is one
  `api.Agent`, never a list, and an `api.ResourceClonedPayload` has one; both
  payloads always state `Generator`, `Creator` and `WasAttributedTo`. This SDK
  refuses an agent that has any other member, as a log written by an earlier
  release may hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: `bus.PrincipalProfile`, `bus.SessionJoined` and
  `bus.SessionLeft` are each a `bus.Of`, no longer a `bus.Emittable`, so `Emit`
  does not take them. A worker's account needs no role.
- **Breaking:** every caller of a call that takes an `instrument` states it,
  nil for none. A type of a caller's own that implements `FrameNamespace`,
  `MarkNamespace` or `BindNamespace` must take it too.
- `servicetexts.ArchivistMessagesRefusalsAnnotationWithProvenance` takes the
  place of `ArchivistMessagesRefusalsAnnotationWithCreator`,
  `ArchivistMessagesRefusalsExecutorNotSoftware`,
  `ArchivistMessagesRefusalsGeneratorNotExecutor`,
  `ArchivistMessagesRefusalsMultiAgentAnnotation` and
  `ArchivistMessagesRefusalsMultiAgentCreate`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `api.CreateFromTokenOptions` has a `StorageUri`, which
  `Yield.CreateFromToken` sends as it is given, and a call that gives none is
  refused. The SDK made the place from the clone's title, at the root of the
  working tree, so two clones with one title shared a file, and a title with no
  letter a to z and no digit failed. `mediatypes.StorageURI`, which made it, is
  gone. `mediatypes.StorageFileName` still makes a file name from a title, for a
  program that proposes a place.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave an error alone, which is now the second result.
  `Frame.AddEntityType` gives true for a type the knowledge base did not have,
  and `Frame.AddTagSchema` for a schema that is new or differs from the one
  under its id; each gives false where there was nothing to change.
  `Frame.AddEntityTypes` gives the types that were new, in the order they were
  given. A type of a caller's own that implements `FrameNamespace` must too. An
  Archivist that does not say is refused.
- **Breaking:** an add that changes nothing is not recorded, and
  `frame:entity-type-added` or `frame:tag-schema-added` does not follow it
  (protocol#296). Go by what the call gives, and do not wait for the event.
- **Breaking:** the record has a log for each resource, one for the vocabulary,
  and one for each person and agent, where the last two shared one under
  `__system__` (protocol#296). `api.ArchivistLayoutStreams` takes the place of
  `api.ArchivistLayoutEventStream` and `api.ArchivistLayoutSystemStream`,
  `api.ArchivistLayoutProjections` that of
  `api.ArchivistLayoutSystemProjections`, and
  `api.ArchivistLayoutStreamsResourceTree` that of
  `api.ArchivistLayoutEventStreamTree`. An `api.ArchivistStream` has the `Name`
  of its log, where it had a `ResourceId`. `api.SmelterApplied` and
  `api.WeaverFolded` state which kinds of log each service follows, as
  `Follows`.
- **Breaking:** the Archivist's `getResourceEvents` is at
  `GET /events/resources/{resourceId}`, where it was at
  `GET /events/{resourceId}` (protocol#296).
- Of the functions of `servicetexts`, `ArchivistLayoutStreamsResourcePath`
  takes the place of `ArchivistLayoutEventStreamPath`,
  `ArchivistMessagesHttpResourceEventsBadRequest` that of
  `ArchivistMessagesHttpEventsBadRequest`, and
  `ArchivistMessagesHttpResourceEventsReadFailed` that of
  `ArchivistMessagesHttpEventReadFailed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `Yield.Resource` and `Yield.CreateFromToken` fail as `conflict` for a place
  where a file of other bytes is, or where a resource has one, though it be
  archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there.
  `servicetexts` gains the words of the refusals,
  `ArchivistMessagesRefusalsStorageUriTaken`,
  `ArchivistMessagesHttpUploadPlaceEmpty` and
  `ArchivistMessagesHttpRepresentationPlaceEmpty`.
- `xynologtest.InMemoryContent` replaces no file either: bytes a resource does
  not hold yet, sent to a `StorageUri` where a file is already, fail as
  `conflict`, as they do at a gateway, and nothing of that upload is stored. A
  test that uploads twice gives each upload a `StorageUri` of its own.
- What `xynologtest.InMemoryContent` refuses says its status, 404 or 409, as a
  gateway's refusal does: a `TransportError`'s `Status` said there was none.
  `TransportErrorOfStatus` makes such a refusal.
- **Breaking:** what refers to a resource is an annotation or a conversation
  (protocol#303): the `ReferencedBy` of an `api.GetReferencedByResponse` is of
  `api.IncomingReference`s, each an `api.AnnotationReference`, which takes the
  place of `api.GetReferencedByResponseReferencedByItem`, or an
  `api.ConversationReference`. Each says which it is by its `Kind`, and
  `Member` reads it. A reply whose references have none is refused.
- **Breaking:** the interface `ContentTransport` has `PutMessage`,
  `PutGivenText`, `GetConversation` and `GetConversationRun`, and
  `BrowseNamespace`, `MarkNamespace` and `YieldNamespace` have the methods
  above. A type of a caller's own that implements one must have them too.
  `CacheRefreshNames` has the way to a `Conversation` and to a `Run`.
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names it, so it carries none and is sent again as any other; a text a
  model is given carries none, and the client does not send it again but with a
  renewed credential.
- **Breaking:** an address opens one file of a resource (protocol#314).
  `Auth.MediaUrl` takes the place of `Auth.MediaToken`, and the `GetMediaUrl`
  of `GatewayOperations` that of `GetMediaToken`. Each takes the `checksum` of
  the file beside the resource, and gives an `api.MediaUrl`: a `Url` for what is
  given an address and nothing else, such as an image, a media player or a
  download link, which opens that file for as long as `ExpiresInSeconds` says,
  counted from when it was asked for. They gave a token that opened every file
  of the resource, and did not say for how long. `HTTPTransport.MediaURL`, which
  made an address of one, is gone. A type of a caller's own that implements
  `AuthNamespace` or `GatewayOperations` must follow. An `api.MediaTokenRequest`
  and an `api.GatewayMediaTokenClaims` state their `Checksum`, the claims' an
  `api.GatewayMediaTokenClaimsChecksum`, and an `api.MediaTokenResponse` its
  `ExpiresInSeconds`: a keyed literal that leaves one out still compiles. It needs a gateway of the same Protocol: the answer of
  an earlier one does not say how long its token is good for, and is refused.
- **Breaking:** `xynologtest.StubGateway` is told what `GetMediaUrl` answers by
  its `MediaUrl`, which takes the place of `MediaToken`, and an
  `xynologtest.GatewayCall` states the `Checksum` a call named.
- The sdk conformance driver takes `media-url`, a resource and a `checksum`, in
  place of `media-token`, for Protocol's `sdk/wire/media-url`.
  `api.ConformanceStepBackendBackend` gains
  `ConformanceStepBackendBackendAddressOpened` (protocol#314).
- `servicetexts` gains a function for the checksum a media token states,
  `GatewayMediaTokenClaimsChecksum` (protocol#314).
- `Mark.Delegate` and `Yield.Delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a
  drop, an announcement was refused, or the queue let go of the job. An ask that
  failed and may yet be answered is made again after `JobAskAgain`.
- **Breaking:** a `*JobError` always has the `JobID` of its job, where that of a
  generation which stalled could be the zero `JobId` (protocol#309).
- **Breaking:** the `JobStatusPoll` of `ClientTiming` is `JobAskAgain`, and how
  long a `state.JobsStateUnit` waits to list again after a failure that may
  pass, as before (protocol#309).
- **Breaking:** `bus.ChannelFacts` takes the place of `bus.ChannelSchemas`,
  which gave a channel's `Validate`.
- **Breaking:** `Emit` takes every channel somebody may emit through the
  gateway, and no other. It takes the events of the record, and the replies and
  announcements nothing is validated against, which it did not:
  `bus.WeaveApplied`, `bus.SmeltSettled` and 46 replies are each a
  `bus.Emittable`, as an operation's `Result()` and `Failure()` are. It does not
  take the 13 signals between a client's own parts that it did, which never
  reach the gateway, such as `bus.BeckonHover`, `bus.BindInitiate` and
  `bus.MarkRequested`: each is a `bus.Of`, for a client's own bus alone.
- `bus.BridgedChannels`, `bus.BridgedBroadcasts` and
  `bus.ResourceScopedChannels` name the channels they did, in the order of the
  bus registry's event map. The order of `bus.BridgedChannels` was another in
  each process.
- **Breaking:** `Browse.ResourceAnchoredText` reads the text from the resource's
  files, and never waits (protocol#307). It is one request, for the resource with
  `Accept: application/vnd.xynolog.anchored-text+json`, and the knowledge base
  chooses the text that was read from the display's present bytes (protocol#339).
  An answer is never `unknown`: a resource nobody has is a request that fails.
- `Browse.ResourceGraph` asks for the resource with `Accept: application/ld+json`
  (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `HeldYieldJob`'s `Description` and the `Params` of an
  `api.YieldJobDescription` are each an `api.YieldJobParams`, which is an
  `api.GenerationJobParams` or an `api.AnchoredTextJobParams`, and a `yield`
  job's result may be an `api.AnchoredTextJobDone`. An
  `api.GenerationJobParams` states `Yields`, which is
  `api.GenerationJobRequestYieldsResource`, and is refused without it.
- **Breaking:** a filter of `yield` jobs has `params`, which say what the jobs it
  admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `Engine` of an `api.WorkerEngineHealth` may be absent: a
  worker's engine that reads files for their text has no model. An
  `api.WorkerEngineConfig` is one of the two (protocol#308).
- **Breaking:** the text source of a media type whose text has to be read out of
  its bytes is `mediatypes.TextSourceDerived`, where it was
  `TextSourcePdfTextLayer` (protocol#307), and the anchored text's own type,
  `application/vnd.xynolog.anchored-text+json`, is an `api.SupportedMediaType`.
- **Breaking:** an `api.ExtractionMethod` may be `transcribed`, a text somebody
  wrote out, and is no longer `text-passthrough` (protocol#307).
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `api.BusResumeGapReasonNoLastEventId`. The client asks once more for what it
  holds of the resource, and resumes from there afterwards. It learns the same
  way of what was recorded while its stream was down, or while nobody observed
  the resource, where nothing had come on the scope before. That gap carries
  no `lastEventId`, so `LastSeenId` of an `api.BusResumeGap` is a `*string`.
  `Metadata`, an `*api.BusResumeGapMetadata`, is new, and its `SequenceNumber`
  is the last event the gap stands for.
- A resource's name has at least one character and at most 1,024
  (protocol#338): the `Name` of an `api.PutBinaryRequest` and of an
  `api.CreateFromTokenOptions`, and the `Title` of an
  `api.GenerationJobRequest`, which the document a job writes is called by.
  What an act was done with is bounded too: at most 16 of `api.Instrument`,
  each with at most 64 `Settings`, whose names have at most 64 characters, and
  at most 256 characters in its `Name`, its `Provider`, its `Version` and each
  text among its settings. The `Model` of an `api.Engine` has at most 256 too.
  A knowledge base refuses what is longer.
- **Breaking:** a scan is read in the language its resource is in, and one in a
  language that nothing can read is declined for that (protocol#336):
  `api.ExtractionDeclinedReason`, `api.JobDeclinedReason` and
  `api.SmeltSettledReason` gain `language-not-taken`, such as
  `api.JobDeclinedReasonLanguageNotTaken`. An SDK of 0.8.4 or earlier refuses a
  reply that says so.

### Removed

- **Breaking:** `Job.PollUntilComplete`, which the interface `JobNamespace` no
  longer has, `api.JobPollOptions` and the `JobSilence` of `ClientTiming`
  (protocol#309). `Mark.Delegate` and `Yield.Delegate` give a job's end when it
  comes, and a `state.JobsStateUnit` each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): the streams `Job.Queued`, `Job.Progress`,
  `Job.Complete` and `Job.Fail`, with `api.JobEvent`, `api.JobCompleteCommand`
  and `api.JobFailCommand`; `api.JobErrorCodeStalled`; the stall deadline of a
  generation; and `WillRetryAfter`, for the dispatcher alone decides whether a
  job is tried again. `Job.Announce` gives each job as it stands.
- **Breaking:** the realm's role `xynolog-worker` (protocol#328): the queue asks
  who a worker is, and for no role.
- **Breaking:** package `discovery` (protocol#317). It read the document a
  launcher wrote of the knowledge bases it manages, for Xynolog's web app, and
  both are gone. The document's types leave `api` with it: `DiscoveryDocument`,
  `DiscoveryState`, `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so
  does `ClientDiscoveryAbsent`, the table of those reasons. What a launcher
  manages is its control API's to say, in an `api.KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317):
  `api.ServiceRoleBrowser` and `api.SettingsPathParamsDocumentBrowser`, and its
  stack document's types, `api.Browser` and `api.BrowserSpec`. A launcher
  released before this still names the role in its status, so a program that
  reads one moves with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): `RouteGetResourceJsonLd`,
  `ArchivistRouteGetResourceJsonLd`, `ResponseHeaderLink` and
  `servicetexts.ArchivistMessagesHttpJsonldNotFound`. A resource's own address
  gives its description to who asks for `application/ld+json`, by
  `RouteGetResourceRepresentationAsLdJson`.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `api.AnchoredTextEntry` and the other types of an entry, its
  stamp and its write; the reason `unknown` for a text's absence; the channels
  `smelt:rebuild-anchors`, `-ok` and `-failed`; `PdfsAtOnce` and
  `AnchoredTextDir` of the services' settings; the functions of `servicetexts`
  for what is gone; and the span `content.get_anchored_text`.

### Fixed

- A client's own bus is given a reply before the request that awaits it has it.
  What a program published as soon as its request was answered could be heard
  before the reply: a `state.MatchStateUnit`'s `match:search-failed`, before
  the gateway's that it was told by.

## 0.8.4

### Added

- `protocoldata`: Protocol's printed tree, read into this module's types
  from the root a test names. `LoadX(root)` reads each of Protocol's tables
  as `api`'s type of its schema where `api` has one, else as a type of
  `protocoldata`'s own written from the table's model, each oneOf a struct
  with a field for each member, of which the one a row is is set.
  `LoadSchema(root, id)` reads a schema by its `$id`; `LoadOpenapi`,
  `LoadArchivistOpenapi`, `LoadSdkSuite` and `LoadWorkerSuite` read the
  OpenAPI documents and the conformance corpus's suites as their JSON; and
  `Tables` and `SchemaIDs` list what it has. A file missing from the tree,
  or one that does not read as its type, panics. This module's tests read
  Protocol through it alone, and a product's tests can too.
- `api.DeriveViews(graph, resource, annotation)`: the views of a knowledge
  graph's main resource, read off it flat as the generated
  `api.KnowledgeGraphViews`. Its `Connections` are the edges out of the main
  resource that are no citation, each an `api.GraphConnection`; its `CitedBy`
  the resources that cite it, each an `api.GraphCiter`, and `CitedByCount`
  how many; its `SiblingEntityTypes` the entity types of the annotations on
  it but the focal one, `annotation`, where it is given. The `ResourceId` of
  each connection and citer is an `api.ResourceId`, so `api.DeriveViews`
  fails on a citer or a connection's target that is no resource's id.
  Protocol's `librarian/derive-views-cases.json` holds it.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `api.KnowledgeGraphViews`, `api.GraphConnection` and `api.GraphCiter`: the
  types of Protocol's component schemas of a knowledge graph's views
  (protocol#176), generated as every component's is.
- The sdk conformance driver's `emit` takes `continuing`, a W3C traceparent,
  and makes the emit in a span of its own, `caller`, whose parent is that
  trace context, and given `child` as well, in caller's child, `callee`, for
  Protocol's `sdk/wire/emit-trace-dropped`.
- `api.ConformanceHeldJob`, with its `description` of either verb:
  the job a worker driver's claimed line reports (protocol#184), every member of
  `api.HeldJobRecord` and the held job's `description`.

### Changed

- **Breaking:** Protocol 330d400 (protocol#263): a knowledge base's DID has one
  spelling, and `api.KbDid` refuses every other. A part of its domain is ASCII
  letters, digits, `.`, `-` and `_`, written as themselves, and any other
  character percent-encoded in upper case, but for `~`, which it never holds;
  and none is empty, `.` or `..`. So `did:web:localhost%3a4000`,
  `did:web:example.org:%72esearch` and `did:web:bücher.example`, which it took,
  it refuses. The `domain` a project file states, `roots init` is given and a
  knowledge base's identity holds is held to the same rule.
- An account has one token in a process (protocol#221). `ServiceToken.Renew`
  renews a token of the account that was refused or fell due, while it is the
  one held, and otherwise gives the one held with no grant. The agent renews
  by naming the token it holds to its `AgentConfig.Service`, on its schedule
  and when the gateway refuses it, where it made a grant of its own each
  time. So a token that falls due, or that the agent and another client of
  the account are both refused, is renewed for both by one grant, however
  many times it is named.
- **Breaking:** Protocol 88fd682 (protocol#225): a Neo4j graph is reached at
  one uri, whose scheme picks Bolt or the Query API, and Neptune goes.
  `api.Neo4jUri` is new: the type of `api.Neo4jGraphConfig`'s `uri` and of a
  knowledge base's external graph store's, each a string before.
  `api.NeptuneGraphConfig` and `api.GraphConfig`'s Neptune variant are gone,
  and Protocol's graph codec cases have no `referenceResolved` part.
- Protocol 88fd682 (protocol#226): `protocoldata.LoadGraphStoreCases` reads
  Protocol's new `graph/store-cases.json`, what a graph store answers after a
  history of writes, as `protocoldata.GraphStoreCases`. No SDK reaches a graph
  store, so the SDK runs none of its cases. protocol#223 and protocol#224
  change nothing the SDK holds.
- Protocol ae8a5b1 (protocol#228, protocol#231): the inference drivers' words
  and log lines, the providers that take a key and what each is called, and a
  Librarian's refusals to start are rows. `api.WorkerMessages.Factory` is new,
  of `api.WorkerMessagesFactoryItem`: the refusals of the factory that makes
  an engine's client. So are `api.WorkerMessages.Said`, of
  `api.WorkerMessagesSaidItem`, and `api.WorkerMessages.StopDetails`, of
  `api.WorkerMessagesStopDetailsItem`: the words an Anthropic refusal's
  `{said}` and a withheld answer's `{why}` are made of.
  `servicetables.LibrarianMessages`, an `api.LibrarianMessages`, holds the
  words of the Librarian's refusals to start.
  `servicetables.InferenceProviderKeys`, an `api.InferenceProviderKeys`, says
  of each provider, by its name, whether it takes a key (`always`, `where-set`
  or `never`) and what it is called, each an
  `api.InferenceProviderKeysProvidersValue` whose `Key` is an
  `api.InferenceProviderKeysProvidersValueKey` and whose `Called` is a text.
  `protocoldata.LoadLibrarianMessages` and
  `protocoldata.LoadInferenceProviderKeys` read the two tables from Protocol's
  tree. `servicetexts` gains a function for each new text: the factory's, such
  as `WorkerMessagesFactoryKeyRequired(called)`; the Librarian's own refusals
  to start, `LibrarianMessagesBoot*`; the Worker's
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
  `servicetables.WeaverMessages`, an `api.WeaverMessages`, holds the Weaver's,
  and `protocoldata.LoadWeaverMessages` reads it from Protocol's tree.
  `servicetexts` gains a function for each placeholder of a logged field,
  `WeaverMessagesLogged*`, such as
  `WeaverMessagesLoggedRebuildMalformedFieldsError(fault)`. `api.Fault`'s
  `String` is generated from Protocol's new `client/fault-words.json`, word
  for word what it was. `api` types no table of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `Gather.ReferencedBy` takes filters, an `*api.ReferencedByFilters` of
  `Motivation`, `Offset` and `Limit`, after the resource, nil for none, and
  answers a `*Cached[api.GetReferencedByResponse]`, where it answered the list
  of them all. A page has 50 of them where no limit is stated, and 100 at most,
  and its `Total` counts them all. The live query is kept per resource and
  filters, and an event that asks again for what refers to a resource asks
  again for each page of it held. The `browse_related` tool takes `limit` and
  `offset`, and answers `total`, `offset` and `limit` beside its page. A
  `GatheredContext` states the most nodes, edges, related texts, similar
  passages, suggested references and entity types it holds: one with more is
  refused as malformed, as is any object with more members than its schema's
  `maxProperties`, which the SDK now reads.
- Protocol 07ea031 (protocol#237 to protocol#241): a worker's messages for a
  `yield` job to PDF are rows. `servicetexts` gains a function for each new
  text: its three errors, such as `WorkerMessagesErrorsPdfUncompiled(said)`,
  what is said of a compile that was ended, and the fields of its logged rows.
  The worker's prompt cases hold a prompt that asks again for a PDF whose
  source did not compile, with what it hands back
  (`protocoldata.WorkerPromptCasesRepair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `api.LibrarianMessages` gains `Logged`, and
  `servicetexts` a function for each text a row fills, such as
  `LibrarianMessagesLoggedTextScoresFieldsResources(resources)`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `ServiceEnvironmentBootRefusalsRefusalsInvalid` of `servicetexts` writes that
  line, and its last parameter is `fault`, where it was `members`: what
  `api.Fault`'s `String` says of the document's first fault, in place of a line
  for each way the document is not its schema's. A call that gives its
  arguments by position still compiles, and says the wrong thing until it is
  given the fault. The functions that wrote those lines are gone:
  `ServiceEnvironmentBootRefusalsMembersMissing`,
  `ServiceEnvironmentBootRefusalsMembersUndeclared`,
  `ServiceEnvironmentBootRefusalsMembersOther`, `WorkerMessagesReasonsMissing`
  and `WorkerMessagesReasonsOther`. So are `WorkerMessagesBootInvalid` and
  `LibrarianMessagesBootInvalid`:
  `ServiceEnvironmentBootRefusalsRefusalsInvalid` writes a Worker's refusal,
  given `worker` and `WorkerConfig`, and a Librarian's, given `librarian` and
  `LibrarianConfig`. The types `api.ServiceEnvironmentBootRefusalsMembersItem`
  and `api.WorkerMessagesReasonsItem` are gone with `Members` of
  `api.ServiceEnvironmentBootRefusals` and `Reasons` of `api.WorkerMessages`.
  The table of the shared refusals lists the Smelter among its `services`, and
  the Weaver's `boot` has the rows `unnamed`, `unreadable`, `not-json`,
  `invalid` and `unset`.
- Protocol ce5d8f8 (protocol#244): the messages a Worker logs that a reader of
  its output relies on are rows, and `servicetexts` gains a function for each
  text a row fills, such as `WorkerMessagesLoggedClaimDeclinedFieldsDomain`.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of `servicetexts`, `WorkerMessagesErrorsRefused` is the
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
  `Providers` in `api.InferenceProviderKeys` are each an inference provider, a
  string before.
- Protocol ce5d8f8 (protocol#245): `protocoldata.LoadInferenceDriverCases`
  reads Protocol's new `inference/driver-cases.json`, what a driver of Google,
  OpenAI or Together sends and how it reads each answer, as
  `protocoldata.InferenceDriverCases`. No SDK calls a provider, so the SDK runs
  none of its cases. `api.ServiceTelemetryTelemetryMetricsItem` gains `Unit`,
  what a metric's values are in.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. `RetryRuleJob` is the
  rule that says so, and it answers that the status is worth another attempt,
  where it answered that it was not.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `api.LibrarianHealth` requires `Stream`, `Stores` and
  `Models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `api.LibrarianStoreAsked` and
  `api.LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256):
  `servicetexts.LibrarianMessagesBootSchemaUnheld` is a Librarian's refusal to
  start with a model that holds no reply to a schema.
  `servicetables.LibrarianPlaces` is `librarian/places.json`, how many requests
  of a channel it answers at once and how many wait, and
  `servicetexts.LibrarianMessagesFailuresBusy` is what it says to one more. The
  other messages it logs of its own have a function for each text they fill.
- Protocol cf5c3f7 (protocol#255) and 330d400 (protocol#263):
  `protocoldata.LoadIdentifiersLinkCases` reads Protocol's new
  `identifiers/link-cases.json`, how a link to a knowledge base, a resource or
  an annotation (`xyno:` and the knowledge base's DID, then `/resources/<id>`,
  then `/annotations/<id>`) is written and read, as
  `protocoldata.IdentifiersLinkCases`. The SDK writes and reads no link yet, so
  it runs none of its cases.
- Protocol 1e7bd6e (protocol#257): `api.InferenceLimits.ContextTokens` is the
  most input a model takes, which is its window but for a model of OpenAI's or
  Together's that the model catalogue says reads less.
  `protocoldata.InferenceDriverCasesModelsValue` gains `MaxInputTokens`, the
  most input a case's model reads, where the case states it.
- **Breaking:** Protocol 870ead1 (protocol#196): a knowledge base's DID is a
  kind of id. `KbDid` returns an `api.KbDid`, the type `api.LibrarianHealth`,
  `api.SmelterHealth` and `api.WeaverHealth` take for `Kb`, where it returned an
  `api.UserId`. `api.KbDid` is made only by `api.ParseKbDid`, which refuses text
  that is not `did:web:` and a domain, where it was a string any text made.
  `api.ConnectionIdentity.Did` is an `api.KbDid`. At Protocol d4dc079
  (protocol#198), so are `api.NewKnowledgeBase.Did`, `api.KnowledgeBase.Did`,
  `api.Expected.Did`, `ExpectedDid` in `api.BeginAuthorizationOptions`,
  `api.SignedIn` and `api.PendingAuthorization`,
  `api.KbReadVerdictConflict.ObservedDid`,
  `api.KbIdentityConflict.ExpectedDid` and `ObservedDid`, and the launcher's
  `api.DiscoveredKB.Did` and the `Did` of `api.CodespaceRoot`,
  `api.LocalRoot` and `api.KnowledgeBaseStatus`, where each was a `string`.
- Protocol 73edfc4 (protocol#176 to protocol#179, and protocol#181):
  Protocol is written as OCaml values in `definitions/`, and the generator
  reads that model, not Protocol's files. The schema texts, the MCP tools' schemas and the carried
  tables are the JSON Protocol's printer writes: the same values, with each
  object's members in the printer's order, and the descriptions as Protocol
  now words them. The names of the sign-in store's files and the byte a
  Windows writer locks come from Protocol's `sign-in-store/names.json` table,
  with its docs, and no longer from the store's README. Nothing the SDK does
  changes.
- `api.ConformanceDriverLineClaimed`'s `claimed` is now
  `api.ConformanceHeldJob`, not `api.HeldJobRecord`: a worker driver's claimed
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
  `protocoldata.BusRegistry` gains `MayEmit`,
  `protocoldata.LoadAnnotationsRegionCases` reads the new table, and
  `servicetexts` gains `GatewayMessagesMessagesNotEmitted` and
  `GatewayMessagesMessagesEmitForbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- **Breaking:** the SDK takes Protocol's F478 and F483: received or stored
  text that holds a number past the greatest double (`1e400`, `-1e400`, an
  integer of 400 digits), or a raw character below U+0020 in a string, is
  no JSON wherever it holds it, off the stream as on it. Each reader holds
  text to `required.NotJSON` before it reads any of it. A response's body
  holding such a number in a member its type does not read, or in a union,
  is refused as `malformed`, where it was read. A kept cache document
  holding one in an entry's key or value keeps nothing, where it dropped
  that entry alone and kept the rest. A token's claims holding one are
  none, so `TextClaim` reads no claim of it, where it read the others. An
  issuer's answer (a token, a device authorization, its OpenID or
  protected-resource metadata) holding one is no answer, where a member it
  did not read was ignored and a lifetime past the greatest double made a
  token used and not kept. The stored places of a stream and the registered
  knowledge bases holding one are none, where each entry was read on its
  own. The sign-in store's file holding one is `not a JSON object`, as a
  file that is no JSON is, where it said it `holds a number no double
  holds`. A raw control character was refused by each already, as
  encoding/json refuses it.
- **Breaking:** the SDK takes Protocol's F487: an annotation's id takes
  each whole number its body holds at the exact value its text states, and
  one whose magnitude is past 2^53 has no id. `annotations.AnnotationOfSpan`
  and `annotations.AnnotationOfResource` refuse a body holding one with an
  error, where `9007199254740993`, `-9007199254740993`, `9007199254740994`
  and every whole number up to the greatest int64 were written as their
  digits, and `9007199254740993.0` and `9.007199254740993e15` as the double
  nearest them, 2^53. A number whose text is not whole is refused even
  where the double nearest it is. Ids at or below 2^53 do not change.
  `protocoldata.AnnotationsIdCasesCasesItem` is a case `Derived` or
  `Refused`, each its own type.

### Fixed

- `XynologBrowser` changes its knowledge bases one change at a time. One removed
  while another was being recorded, as a session that comes up records what its
  knowledge base says of itself, came back, held and stored.
- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- A held job sends every message in its own trace (WORKER-CONTRACT T1): its
  start, progress, checkpoints and settle, its commits, and the question an
  unacknowledged commit asks. Sent under a span of the job's trace, a
  message is sent in that span, so a worker's spans for the job nest. Sent
  under a span of another trace, it continues the job's, where it was sent
  in that other trace; under none, it continues the job's, as it did. The
  worker conformance driver takes `continuing`, a traceparent, on `start`,
  `progress`, `checkpoint`, `commit`, `complete`, `fail` and `cancel`, and
  runs the operation in a span of its own, `elsewhere`, in that trace and
  not in its span for the job, as Protocol's `worker/job-trace-elsewhere`
  asks.

## 0.8.3

### Added

- Package `schematexts`: the texts a service or the launcher validates
  against, each JSON as Protocol states it. `GatewayOpenAPI` and
  `ArchivistOpenAPI` are the two OpenAPI documents, bundled whole, as the
  gateway serves its own. `ServiceSchemas` is the component schemas and the
  services' own, as JSON Schema draft 7. `ControlSchemas` is every schema a
  control message is read against, and every schema those refer to, by its
  `$id`. `StackSchemas` is the same for a stack document, and
  `StackKindSchemas` gives the `$id` of each kind's schema, with the project
  file's by its title.
- `control.Methods` and `control.Notifications`: every method's row and every
  notification's, in `control/methods.json`'s order. `control.ErrorDataSchema`
  is the `$id` of the schema a failed request's error data is read against.
- `xynolog.ArchivistConnectSeconds` and `xynolog.ArchivistReadSeconds`: how
  long a caller waits for the Archivist, its document's `x-xynolog-limits`.
- Package `mcptools`: the tools `xynolog mcp` serves, from Protocol's
  `mcp/tools.json`. `mcptools.Tools` is every `mcptools.Tool` in the order
  `tools/list` gives them, each with its name, title and description, the
  client methods it calls, its read-only and destructive hints, and its input
  and output schema as JSON text.
- `api.McpTools` and its parts, the type of Protocol's `mcp/tools.json`.
- `bus.ChannelSchemas`: each channel, by its name, and the component schema the
  gateway validates a payload emitted on it against, `nil` where it validates
  none, for every channel of Protocol's `bus/registry.json`.

### Changed

- **Breaking:** `control.Method[P, R]` embeds a `control.MethodRow`, and
  `control.Notification[P]` a `control.NotificationRow`. The rows add
  `ParamsSchema` and `ResultSchema` (a notification's `ParamsSchema`), the
  `$id` of each schema it is read against. Reading `Name`, `Exclusive`,
  `Sends` and `From` is unchanged; a composite literal of either names its
  row.

## 0.8.2

### Added

- `api.CodeVocabularies`, each vocabulary of Protocol's `errors/codes.json` by
  the name a schema's `x-xynolog-codes` names it by, with its codes in its
  order: a text such a schema states is a code of the vocabularies it names when
  it is one of their codes. The shape cases' `x-xynolog-codes` rows hold each
  code to it.
- `xynolog.ControlServiceGroups`, Protocol's `control/service-groups.json`: the
  group each service role is in, as `xynolog status` shows them together and
  `--group` starts and stops them, each group's roles in the order status reads
  them.
- `Answer(ctx, wire, op, asked, refused, handle)`, the wire's `answer`: a
  service answers a request of an operation it read with `Heard` or a typed
  read, as `bus/answer-cases.json` says. The handler runs in the request's
  trace; its result goes on the result channel, and an error it fails with on
  the failure channel, a `*api.CommandError` as it is and any other as a
  `CommandError` of its message, beside the operation's `FailureNames` as the
  request states them. A refusal is never handled, and is answered with its
  words when it carries a correlation id and states what the failure names.
  `*api.CommandError` is an `error`.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `servicetables.LibrarianFollowed`,
  `servicetables.SmelterApplied` and `servicetables.WeaverFolded`, and the
  messages more than one service logs are
  `servicetables.ServiceTelemetryMessages`. A confirmed knowledge base is
  logged from that shared row, so
  `servicetexts.ServiceTelemetryMessagesLoggedConfirmedFieldsDomain` and its
  `did` beside it take the place of
  `WorkerMessagesLoggedConfirmedFieldsDomain` and its `did`. The logger's
  simple line states its {message}, so
  `servicetexts.ServiceTelemetryLogLinesLoggerSimple` fills it.
- Package `servicetexts`: a function for each text of the services' tables
  that is filled, beside package `servicetables`. Each of the text's
  placeholders is a parameter, in the order they appear:
  `ArchivistMessagesRefusalsUnassignedJob(channel, jobId, resourceId)`. An
  event file's number is a `uint64`, written in the table's `digits`.
- The Librarian's answer formats (protocol#157),
  `servicetables.LibrarianAnswerFormats`, an `api.LibrarianAnswerFormats`,
  with the other tables the services keep to: the schema of one element a
  prompt asks a model for, by the prompt's name (`score`,
  `reference-suggestions`), as it is sent: the schema's body, without its
  `$schema` and `$id`.
- `Received`, which marks a frame's arrival as a transport marks each frame
  it receives (a `bus.recv:{channel}` span in the trace it was sent under, a
  root of its own for one sent under none), and returns the trace the frame
  is delivered in. The SDK's transport and `xynologtest.FaultyTransport`
  both mark arrival by it.
- `api.JobEventKind`, Protocol's kinds of a delegation's event. A
  `JobEvent`'s JSON names its kind by it.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- Package `control`, the launcher's control API: each method a
  `control.Method[P, R]` and each notification a `control.Notification[P]`,
  typed by `api`'s types of their schemas, with whether a method is exclusive,
  what it may send, and who sends a notification (`api.ControlSender`).
- `ControlErrorCode`, the control API's error codes, generated with the other
  error codes.
- `RetryRuleJob`, the rule a job's retry budget follows. Every rule reads
  Protocol's `retry/rules.json`, which the package carries as the generated
  `api.RetryRules`, where it restated the table's statuses and methods.
- The gateway's routes are exported (`GatewayRoute`, `RouteGetHealth`, …), as
  are the headers its operations name (`HeaderIdempotencyKey`, …) and the
  query parameter a media token goes in (`MediaTokenQuery`).
- `HTTPTransport.MediaURL`: where a reader that sends no bearer reads a
  resource's representation with a media token.
- `ServiceEnvironmentVariable`: every environment variable a Xynolog service
  reads, as `service-environment/variables.json` names it.
- Package `servicetables`: every table the services keep to (the archivist's
  layout, messages and default entity types, the jobs' budgets and
  storage, the bus's reply bounds, the worker's answer formats, the
  environment and telemetry tables and the rest), each a value of `api`'s
  type of its own schema, read from the table as Protocol holds it.
- `ArchivistRoute`: each operation of the Archivist's HTTP surface, its method
  and its path (`ArchivistRouteGetHealth`, `ArchivistRouteStoreResource`, …).
- `api.ControlRpcCode`, each code of `control/rpc-codes.json`
  (`api.ControlRpcCodeInternalError`, …), and `ControlErrorCode.Rpc` and
  `Retryable`: the JSON-RPC code each control error code is answered with, and
  whether a request it failed is worth sending again, generated from
  `control/rpc-codes.json` and `errors/codes.json`.
- `discovery.DiscoveryURLPath`, where a launcher's discovery document is,
  generated from `client/surface.json`.
- `api.Fault.String()`: what every SDK says of a fault, as a refused frame's
  error says it (``it has no `member` ``, ``its `member` is malformed``, or
  `it is malformed`).
- `xynolog.UploadSourceFailed`, the `*TransportError` coded `error` that an
  upload whose source failed ends with, the source's own error its cause.
  `HTTPContentTransport` and `xynologtest.InMemoryContent` both fail a source
  with it, and both hold it to the length it states by the same reading: a
  source that cannot be opened, whose read fails, or that gives more or fewer
  bytes than its `Length` fails the double's upload as it fails one over HTTP,
  and the double closes what it opened.
- `bus.Operation.Replies()`: an operation's replies, as `bus.Operations`
  holds them by its request channel.
- `HeldMarkJob.Description()` and `HeldYieldJob.Description()`: a held job's
  params as the worker read them, `api.MarkJobParams` for a `mark` job and
  `api.GenerationJobParams` for a `yield` job, without what the dispatcher
  adds (protocol#148, WORKER-CONTRACT R3). The params are read once, when the
  job is claimed; whoever holds the job reads them here, not from
  `Record().Params`.

### Changed

- Protocol 716b8d1 (protocol#170): the SDK runs its new rows. The frame-cases
  runner holds each refusal to the payload its row states, the frame's
  payload as it came or none, and a reply that is no JSON reaches no
  request; the number-cases and session rows read a number below the least
  positive double as 0, refuse an exponent no 64-bit integer holds, and give
  a token whose `exp` is NaN, Infinity or `1e400` no expiry. The SDK already
  did each: nothing it does changes.
- **Breaking:** Protocol 5c4b99d: a `api.Root` is one of two, told apart by its
  `placement`: a `api.LocalRoot`, a clone on this machine, which always states
  its path and whether it is present; or a `api.CodespaceRoot`, a codespace
  stack, which states its repository and codespace. Each holds only what its
  placement has, where one record held each member as optional.
- **Breaking:** a service is named by a `api.ServiceRole`, not a text:
  `api.LogRecord.Service` and `api.LogsFollowResult.Services` hold them.
- **Breaking:** the gateway's headers are two groups, those its operations are
  asked with (`RequestHeaderIdempotencyKey`, `RequestHeaderTraceparent`,
  `RequestHeaderTracestate`) and those they answer with
  (`ResponseHeaderCacheControl`, `ResponseHeaderLink`,
  `ResponseHeaderRetryAfter`, `ResponseHeaderWWWAuthenticate`), in place of the
  one group of `Header…` constants.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  The HTTP transport's stream refuses a frame whose payload holds a number
  that rounds past the greatest finite double to an infinity (`1e400`,
  `-1e400`, an integer of 400 digits), `malformed` at the member that holds
  it, where it delivered the frame with the number's text. The member is
  named as any fault's is, an array adding no step (`payload.items.share`).
  A fault of the frame's own is found first, and of two such numbers the
  first the line holds. The `*api.FrameRefusal` goes to the channel's
  readers with no payload, as does any refusal of a frame whose payload
  holds such a number, and a request awaiting the frame's correlation id
  fails at once. `1.7976931348623157e308` is delivered. The Required table
  holds such a number to its shape as the infinity it rounds to, where the
  whole value was given unread.
- **Breaking:** the SDK takes protocol#163 and protocol#165. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an
  `attempt`, a page, a format version, a sequence number or a `limit` below
  1; a `RequestId` below -(2^53 - 1). A status a failure or a conformance
  step states, `api.ConformanceFailure.Status` and
  `api.ConformanceStepWire.Status`, is a `*api.HttpStatus`, where it was a
  `*int`.
- The package documentation no longer names a launcher that consumes the
  module by a replace directive, nor a REST client in package `api`: it
  names the wire types there, and the module's release tag.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- **Breaking:** the SDK takes protocol#156: `Decoded` is `Heard`, Protocol's
  `bus.heard`, as every SDK names it. It is what a typed read of a channel
  gives for one frame its transport carried, or the refusal given in a
  frame's place; what names another channel is a `*TransportError` coded
  `error`, as it was.
- **Breaking:** the SDK takes protocol#154: every number `WireJSON` writes
  is written as ECMA-262's Number::toString writes the double nearest it,
  including one the SDK kept as the text it was read as: a union's member, a
  `json.Number`, and a received frame's payload in the bus log. A union read
  off the wire was written back as read (`1E2`, `2.50`), and is now written
  `100`, `2.5`; an integer past 2^53 is written as its nearest double. A
  number past the greatest double (`1e400`) is refused as a NaN is.
- **Breaking:** the SDK takes protocol#155: a signal whose payload does not
  write, one holding a NaN or an infinity, fails in the caller's own call,
  and nothing is published or sent. Every signal returns an `error`, where
  it returned nothing: `Beckon.Hover`, `Beckon.Sparkle`, `Bind.Initiate`,
  `Bind.ReportBodyError`, `Browse.Click`, `Browse.OpenResource`,
  `Browse.ResourceViewed`, `Mark.Request`, `Mark.Submit`,
  `Mark.ReportDeleteError`, `Match.RequestSearch` and `Yield.Clone`, and the
  namespace interfaces that declare them. The error is the one an emit gives
  such a payload, a `*TransportError` coded error. `Browse.ResourceViewed`,
  which is sent and not awaited, writes its payload before it hands it to
  the send; a failure of the send is still told on the transport's failures.
  `state.NewHoverDwell` is no longer given `Beckon.Hover` itself, whose
  signature differs from its `say`, but a func that calls it. A test holds a
  signal holding a NaN to the error, and to publishing nothing.
- **Breaking:** the SDK takes protocol#153: a payload's `number` member is
  written as ECMA-262's Number::toString writes its double (RFC 8785
  § 3.2.2.3), as Protocol's `json/number-cases.json` states. A payload
  emitted, or sent as a request, writes negative zero as `0`, where it wrote
  `-0`; every other number it already wrote so. A test holds every case of
  the table on the emit path.
- **Breaking:** the SDK takes protocol#151. `api.ConformanceCaseTelemetry` is
  a text, `recorded` or `dropped` (`api.ConformanceCaseTelemetryRecorded`,
  `api.ConformanceCaseTelemetryDropped`), where it was the boolean `true`,
  and `api.ConformanceCaseTelemetryTrue` is gone.
  `api.ConformanceDriverLineFrameFrame` has `Trace`: the wire driver's frame
  line carries the trace the frame was delivered in, its `Frame.Trace`, and
  none when it was delivered in none. A driver's tracer takes its sampler
  from `OTEL_TRACES_SAMPLER`, which OpenTelemetry's SDK reads: under
  `always_off` it exports no span, and its metrics all the same.
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. The bus log names an op by it, where it named it by
  its own `busOp`.
- A bus log line shows the trace what it says travels in, as Protocol's
  `service-telemetry/log-lines.json` states: an emit's, an upload's and a
  read's, the trace the traceparent it is sent with names; a frame's, the
  trace it is delivered in, where it showed the trace of the context the line
  was written in. What travels in no trace has no `trace=` part.
- **Breaking:** `xynologtest.FaultyTransport` gives a frame emitted through
  it, the one that comes back to its listeners and the one `Emitted` keeps,
  the trace it was sent in, written as W3C trace context, as a gateway stamps
  the trace its request carried (EVENT-BUS § Trace context on a relayed
  frame). Its `Trace` was always nil. A frame sent in no trace still has
  none.
- **Breaking:** a trace is read and written as the wire carries one, W3C
  trace context, whatever propagator the process installed, or none (EVENT-BUS
  § Trace context on a relayed frame). `Continuing` continues a carried trace
  with no propagator installed, or one that writes no W3C trace context,
  where it gave back the context as it came. Every request, an emit among
  them, carries the `traceparent` and `tracestate` of the trace it is made
  in, where it carried what the installed propagator wrote: nothing with none
  installed, as OpenTelemetry's default is. Headers other propagators write,
  `baggage` among them, no longer travel to the gateway, which reads W3C
  trace context alone. A frame's arrival span is a child of the trace the
  frame brought, whatever propagator is installed, and `Frame.Trace` and
  `Delivered.Trace` state that span's trace when the installed tracer
  records it, where with no propagator installed its arrival span began a
  trace of its own. When the tracer does not record it, as a sampler that
  follows its parent does not for a trace sent unsampled, they state the
  trace as the frame brought it, where they stated the unrecorded span's
  ids. The conformance driver installs no propagator.
- **Breaking:** the SDK takes protocol#149, pinned at its merge. A frame
  sent under no trace, on any channel, whose arrival span
  (`bus.recv:{channel}`) the installed tracer's sampler drops is delivered
  in no trace: `Frame.Trace` and `Delivered.Trace` are nil, where they
  stated the dropped span's ids, written unsampled (`-00`). Such a frame is
  delivered in its arrival span's trace only when the tracer records that
  span, and with no tracer installed in none, as before. A held job whose
  reply's arrival span was dropped still states a trace (WORKER-CONTRACT
  T1): one begun for it, its ids drawn from a cryptographic source and
  written unsampled, never the dropped span's.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `api.ConformanceStepBackendTurnedAwayRefused`,
  whose one value is `api.ConformanceStepBackendTurnedAwayRefusedRefused`, is
  the member where `api.ConformanceStepBackendTurnedAwayText` was.
- The conformance driver sets each timing row a case overrides by its name,
  from tables generated from Protocol's `client/timing.json`: the client's,
  the transport's, and the waits a worker's claims keep (`ClaimOptions`).
- The corpus walk holds every case of Protocol's conformance corpora to
  `ConformanceCase`, through the Required table, as the OCaml SDK's does.
- A service account's client secret form posts the grant the generated
  `api.ClientSecretFormGrantTypeClientCredentials` names, where it spelled
  `client_credentials` by hand.
- **Breaking:** The client's namespaces are the interfaces Protocol's
  surface states, generated into `namespaces_gen.go` from
  `client/surface.json`: `Client.Frame` is a `FrameNamespace`, `Client.Browse`
  a `BrowseNamespace`, and so on, where each was a pointer to an exported
  struct. The structs behind them are unexported. Each method takes the
  parameters the table states, in its order, and one a caller need not give
  is a pointer, nil where it is not given:
  - `Browse.Files` takes `dirPath *string` and `sort
    *api.BrowseDirectoryRequestSort`, where the empty string stood for the
    default.
  - `Gather.Annotation` takes `*api.GatherAnnotationOptions`, and
    `Match.Search` `*api.MatchSearchOptions`.
  - `Gather.Resource` takes `*api.GatherResourceOptions`, each option left
    out its default, and `GatherResourceDefaults` is gone. It took
    `api.GatherResourceRequestOptions`, whose zero value sent a depth and a
    count of zero.
  - `Yield.Delegate` takes `stallDeadlineMs *int`, in place of a
    `time.Duration` whose zero stood for the deadline that grows with the
    length asked for.
  - A drive (`Beckon.Attention`, `Click`, `OpenResource`, `SparkleAll`) gives
    `(*int64, error)`, nil where the gateway kept no count, in place of
    `(subscribers int, counted bool, err error)`.
  - `state.GatherStateUnit.GatherAnnotation` and `GatherResource`, and
    `state.YieldStateUnit.Generate`, take what the namespace methods they
    call take.
- The surface test's census of the table's methods is gone: the generated
  interfaces hold the client to the table's methods when it compiles.
- `registry.XynologBrowser` follows what another context writes to its
  storage, as protocol#140 states it (`session/registry-cases.json`,
  `writtenElsewhere`): it holds the knowledge bases the storage holds; when
  the active one is removed elsewhere it activates the first left, or none;
  when the active one's sign-in is deleted elsewhere its session ends and it
  stays active with none; and when a sign-in is stored elsewhere for the
  active one while it holds no session, it opens one. Another context's
  `ActiveKey`, and the sign-ins of knowledge bases not active, change nothing
  it holds. It followed only what is open and last viewed.
- A kind of id's rule reads `\S` as the spec's ECMAScript does, every code
  point but ECMA-262's white space, as the table reads it and the other SDKs
  do: a `UserId` refuses U+000B, U+00A0, U+1680, U+2000 to U+200A, U+2028,
  U+2029, U+202F, U+205F, U+3000 and U+FEFF, which RE2's ASCII `\s` took.
- Every live test states its B19 window, a millisecond where it owes a
  refetch at once. None is raised to a millisecond behind its back, as a
  test that stated none was.
- `registry.NewXynologBrowser` takes its activation of the stored active
  knowledge base's turn before it returns, as the other SDKs' registries do.
  A `SetActiveKb` asked for right after it waits behind that activation and
  overtakes it, where the constructor's activation could run late and put the
  old id back as the active one.
- **Breaking:** a session's `Errors()` is `iter.Seq[SessionSaid]`, a new
  sealed interface that only `*SessionError` and `*TransportError`
  implement, where it was `iter.Seq[Error]`.
- **Breaking:** `DelegationFailure` is sealed: only `*JobError`,
  `*BusRequestError` and `*TransportError` implement it, and
  `RequestFailure` is one. A `Delegation`'s `Events` is
  `iter.Seq2[api.JobEvent[C], DelegationFailure]`, where it was
  `iter.Seq2[api.JobEvent[C], error]`: a job that does not complete gives
  its `DelegationFailure` where the completion would have been, and a
  context done first ends it with neither. Ranging over a delegation already
  waited for or ranged over panics. `Wait` gives a `DelegationFailure`, or
  the context's error when it was done first.
- **Breaking:** the mark and yield state units' `Failure()` is
  `Watched[DelegationFailure]`, where it was `Watched[error]`. Mark job
  parameters that state no motivation of theirs are held there as a
  `*TransportError` coded `error`.
- A mark or yield job whose parameters do not encode, a payload that does
  not encode or is no JSON object, and an emit its transport fails with an
  error of its own each fail as a `*TransportError` coded `error`, the last
  carrying the transport's error. Each was the plain error the encoding or
  the transport gave.
- A test holds `DelegationFailure` and `RequestFailure` to the vocabularies
  Protocol's `DelegationFailureCode` and `RequestFailureCode` are made of:
  each vocabulary is carried by exactly one type that implements the union,
  with its every code, so a vocabulary either side gains or loses fails it.
- A test walks Protocol's conformance corpora (`sdk/wire`, `sdk/live` and
  `worker/cases`) with no gateway, as the Haskell, Kotlin, C#, Swift and
  OCaml tests do: every payload a frame states is read as every typed read of
  its channel reads it and written back as it was, and a recorded event's
  payload as its event's own. Which type each channel is read as is the
  generated `channel_readers_gen_test.go`'s, from the registry. A failure
  whose code no client knows (`failure-codes.json`, `asked6`) is read with
  its code left out, as TypeScript and OCaml read it.
- **Breaking:** A frame's routing is the generated `api.Envelope`, and
  `xynolog.Envelope`, which restated it by hand, is gone. A correlation id or
  a scope a frame does not carry is nil, where it was the empty string and
  the zero `ResourceId`: `Frame` embeds `api.Envelope`, whose `CorrelationId`
  is a `*string` and `Scope` a `*api.ResourceId`. `Transport.Emit`, `Emit`
  and `Publish` take an `api.Envelope`; `EventBus.FramesOn` takes its scope
  as a `*api.ResourceId`, nil for what is published to everyone; and
  `xynologtest.RequestLogEntry` holds `CorrelationId *string` and
  `Scope *api.ResourceId`.
- **Breaking:** A timing record with any member zero is refused, naming each
  member it leaves zero (`ClientTiming.Refused`, `TransportTiming.Refused`),
  where only the all-zero record was. Go has no required field, so a member
  left out is zero, and Protocol's timing table holds every wait, count and
  retry budget member at least 1: a record built member by member that left
  one out waited nothing there.
- **Breaking:** `xynologtest` builds no timing record of its own: a caller
  states it, as a real client and session take it. `TestSessionConfig.Timing`
  is the session's `TransportTiming`, and
  `NewScriptedSessions(answer, random, clientTiming, transportTiming)` takes
  both, where each was the table's values.
- The retry rules and the services' tables are read by one reader, the
  internal `protocoltable.Read`, where `retry.go` and `servicetables` each
  kept a copy of it.
- The SDK takes protocol#134. `api.RequestFailureCode`, a bus or a transport
  code, and `api.DelegationFailureCode`, a job's code or its request's, are
  generated, each made from a code of each of its vocabularies
  (`api.RequestFailureCodeOfBusRequest`, `api.DelegationFailureCodeOfJob`,
  …). A failed request's `*BusRequestError` and `*TransportError` are each a
  `RequestFailure`, whose `RequestFailureCode` is its code as one; they and
  `*JobError` are each a `DelegationFailure`, whose `DelegationFailureCode` is
  the code a delegated job's follower ends with. `RetryRuleFollow` is the
  `follow` rule, and `RetryFacts` has a `Code`. `api.BrowsePanelOpenEvent`
  states `AnchorRect`. Five changes are breaking:
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at the next poll only when the failure's code is one `RetryRuleFollow`
    names (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`,
    `unavailable`). Any other ends `Mark.Delegate`'s and `Yield.Delegate`'s
    `Delegation` with that error, where every failure of the SDK's own was
    asked again. The job is not cancelled.
  - **Breaking:** `xynolog.Error` no longer declares `ErrorCode`: it moves to
    `xynolog.CodedError`, which every failure under a code of
    `errors/codes.json` is. A caller's mistake is an `Error` with no code.
    Read a code with `errors.As(err, &coded)` into a `xynolog.CodedError`.
  - **Breaking:** `registry.XynologBrowser.SetActiveKb` and `SignIn` refuse an
    id the registry holds no knowledge base of with a
    `*registry.UnknownKbError`, an `Error` with no code that names it
    (`KbID`), and change nothing it holds or keeps, where `SetActiveKb` kept
    the id as the active one and built no session, and `SignIn` kept the
    sign-in under it.
  - **Breaking:** `api.BrowseFilesResponse`, which stated what
    `api.BrowseDirectoryResultResponse` states, is gone from Protocol and from
    `api`. `Browse.Files` gives the latter, as it did.
  - **Breaking:** an upload's bytes are an `api.ByteSource`, generated from
    Protocol, a sealed interface of two kinds: `api.ProducedBytes`, an `Open`
    that gives them afresh, from the first byte, and their `Length` when it is
    known; and `api.HeldBytes`, a file the host holds.
    `api.PutBinaryRequest.File` is one, where it was `[]byte`;
    `api.ByteSourceOf(b)` is `b` as `api.ProducedBytes`, each opening reading
    `b` from its first byte, its `Length` `len(b)`. Each sending opens the
    source again, a resend and the one after a renewed credential too, and
    closes the opening, made, refused or abandoned. One whose source states no
    length is sent with no `Content-Length`, chunked; its progress states no
    `TotalBytes`, and its span and bus log line no size. Progress counts the
    source's bytes, where it counted the whole multipart body, and an empty
    source reports a 0. A source that cannot be opened, whose read fails, or
    that gives more or fewer bytes than its `Length` ends the upload with a
    `*TransportError` coded `error`, not retried, where a failed read was
    retried and then `unavailable`; `errors.Is` finds the source's own error
    under it. An opening whose `Close` fails changes nothing of the upload:
    the failure is reported to `HTTPTransport.Failures` as a `*TransportError`
    coded `error`, its cause kept, and never returned. The wire driver answers
    `upload-unsized`.
- The SDK takes protocol#136: `api.HeldBytes{File}` is an `*os.File` the host
  holds, whose length is its size. Each sending reads a held file from its
  first byte with `ReadAt`, through an `io.SectionReader`, so the file's
  offset never moves, and never closes it. Its size is taken from `Stat` as
  the upload begins, for its `TotalBytes`, and again as each sending opens it:
  a file that is then another size, or gives more or fewer bytes than that
  size, fails as a length mismatch. A file whose size or bytes cannot be read
  (one already closed, or opened only for writing) ends the upload with a
  `*TransportError` coded `error`, its cause kept, not sent again. A file
  that `Stat` finds is not a regular file, a directory among them, has no
  size either, on every platform alike, and fails with no cause. One whose
  size cannot be read begins stating no `TotalBytes`, in a `content.put`
  span with no `content.size_bytes`, before it fails, over the transport and
  in `xynologtest.InMemoryContent` alike.
- The SDK takes protocol#137. A held file states one length for its whole
  upload, its size as the upload begins, as #136 made it: every progress
  total is that size, and a sending that finds the file another size fails
  the upload, unsent; no release sent a held file otherwise. The bytes
  constructor is `api.ByteSourceOf`, the name `client/surface.json` gives
  it; no release had another name for it. The wire driver answers
  `upload-held`, an `*os.File` it writes and keeps in a directory of its
  own, and `resize-held`, which rewrites that file in place. One change is
  breaking:
  - **Breaking:** `registry.XynologBrowser.SignOut` and `RemoveKb` refuse an
    id the registry holds no entry of and no sign-in is stored for with a
    `*registry.UnknownKbError` naming it, and change nothing it holds or
    keeps, where each returned as if it had forgotten it. A sign-in stored
    for an id the registry holds no entry of is forgotten as any is, and a
    sign-out revokes it.
- The SDK takes protocol#138, pinned at protocol#142's merge.
  `registry.XynologBrowser.RemoveKb` revokes the sign-in it forgets at its
  issuer, as `SignOut` does, where it revoked none: in the background, at
  the stored sign-in's `revocationEndpoint` when it states one, and an
  issuer that refuses or never answers changes nothing forgotten and holds
  up neither. A held job whose reply arrived in no trace states a trace
  begun for it where its reply is read (`HeldJob.Trace`), where it stated
  none, and every message it sends under a context in no trace is sent in
  it, the `job:fail` the SDK says for params that are not its job type's
  among them. That trace is the reply's arrival span
  (`bus.recv:job:claimed`), a root the installed OpenTelemetry tracer
  begins, when the tracer records it; with no tracer installed, or a
  sampler that drops the span, it is written unsampled (`-00`), its ids
  drawn from a cryptographic source. A frame sent under no trace states its
  arrival span's trace (`Frame.Trace`) whenever the installed tracer records
  that span, whatever propagator is installed, where with no W3C propagator
  it stated none. An event that adds an annotation to a resource's annotation
  list the client holds adds one to the list's `total`; one that replaces
  an annotation keeps it. A bus log line is `log-lines.json`'s `bus`, read
  from `servicetables`, where the SDK restated it: its op one of the table's
  `ops`, generated into `buslogline_gen.go`; its head the table's `line`; its
  parts the table's `parts`, in their order, each with its first
  `characters`; and a `LINGER` line the table's `lingerNote`. Every line is
  as it was. A session's ask of who its token is that
  is answered, a 503 among the answers, is not asked again, as
  `session/cases.json`'s `startup` says; it was asked again on a status the
  `transport` retry rule tries again. One that got no answer is still sent
  once more, and `HTTPTransport.GetCurrentUser` still follows the rule. The
  session table's runners count its asks as the requests a gateway is sent.
  The corpus walk reads how a client turns a payload away off the `emit`
  step that states it (`api.ConformanceStepBackend`'s `TurnedAway`), where
  it kept a table of its own, and names a member it reads without by its
  dot-joined way (`code`, not `$.code`).
- **Breaking:** The SDK takes protocol#143 and #144, pinned at #144's
  merge. A count is an `int`, where it was a `float64`:
  `GetAnnotationsResponse.Total`, `GetAnnotationHistoryResponse.Total`,
  `GetEventsResponse.Total`, `ListResourcesResponse`'s `Total`, `Offset`
  and `Limit`, `GenerationJobRequest.MaxTokens` and
  `GenerationJobParams.MaxTokens` (`*int`), and `InferenceLimits`'
  `ContextTokens` and `MaxOutputTokens`. A value whose count has a
  fractional part, or is below the count's least (a `limit` of `0`), is
  malformed, and a count is written as an integer. A generation's stall
  deadline grows with its whole `maxTokens`. The corpus walk holds an
  integer a payload states to be written back as that integer, not as a
  number with a fraction that equals it.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. `Claims` fails
  it at once with `job:fail`, as `api.FailureClassDeterministic`, with "the
  params of a `<jobType>` job are not `<schema>`'s: " and the first fault as
  its error.
  It sends no `job:start`, hands the job to no one, and claims again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `AnnotationId()` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** a component schema whose value is a text, a number, bytes
  or a list is a defined type, no longer an alias of what it holds:
  `AccessToken`, `Binary`, `ContentFormat`, `CursorsPath`,
  `EnginesWithLimits`, `EphemeralEventId`, `HttpStatus`, `Image`, `KbDid`,
  `PersistedEventId`, `ReplyEventId` and `RunInstance` (`LastEventIds`
  already was one). Each is held as its own schema, where it was held only as
  its kind: a `StoragePersister` of one holds a stored value to that schema,
  so an empty `AccessToken`, or an `HttpStatus` below 100, is an entry the
  cache never kept. A value of one converts to and from what it holds
  (`api.AccessToken(text)`, `string(token)`).
- **Breaking:** Every request waits the timing its caller stated. The eleven
  rows of the timing table a caller sets (`busRequestTimeoutMs`,
  `invalidationWindowMs`, `jobSilenceMs`, `jobStatusPollMs`, `emitRetry`,
  `httpRequestTimeoutMs`, `streamOpenTimeoutMs`, `reconnectMs`, `lingerMs`,
  `seenEventIdsCount`, `lazyRemoveMs`) have no constant of their own:
  `DefaultClientTiming()` and `DefaultTransportTiming()` are their one value,
  and the SDK builds neither, so every maker takes the caller's record.
  - `discovery.HttpDiscovery(url, client, timing)` takes the caller's
    `TransportTiming`, which is required: a launcher's discovery document is
    read within its `HttpRequestTimeout`, where it waited the table's 30 s
    whatever the caller set. One not served by then says so in milliseconds
    (`within 30000ms`), not seconds.
  - `NewWire(transport, timing)` takes a `ClientTiming`, which is required,
    and `Request(ctx, wire, op, payload)` takes no deadline: it waits the
    wire's `BusRequestTimeout`, the client's for `Client.Wire`, as Protocol's
    `wire.request` does with its deadline left out. A caller that must have
    it sooner gives `ctx` a deadline; none longer than the wire's is left.
    `RequestOf` takes its deadline as before.
  - A zero `ClientTiming` or `TransportTiming` states no wait at all, and is
    refused where it is made (`ClientTiming.Refused`,
    `TransportTiming.Refused`), where every request it bounded failed at once
    as unanswered. `StartSession`, `ResumeSession` and `SessionFromKept` fail
    as `session.construct-failed`; `SignInAgent`, `DescribeConnection`,
    `CompleteAuthorization` and `Issuer`'s `Discover`, `Refresh`, `Revoke`
    and `SignInWithDeviceGrant` return the error before anything is asked;
    `NewHTTPTransport`, `NewClient`, `NewWire`, `NewServiceToken` and
    `discovery.HttpDiscovery` panic.
- **Breaking:** `NewStoragePersister[K, V]` panics when `V` is no shape of the
  protocol: a type of package `api` the Required table holds, a slice of one,
  or a text, a number or a boolean. Its values are held to the table as they
  are loaded, and every SDK's persister takes the same value types.
- **Breaking:** The module requires Go 1.27, the Go its tests are built and
  run with. Its tests of a faked network use `httptest.NewTestServer`, which
  is new in 1.27, so 1.26 was claimed and never tested.
- **Breaking:** `Wire` is typed alone. `Wire.EmitOn` and `Wire.FramesOn` are
  gone: a channel named at run time is emitted on and read with the
  transport's own `Emit` and `Frames`. `Wire.RequestOf` is
  `xynolog.RequestOf(ctx, transport, request, payload, within)`, over a
  transport, as Python's and Kotlin's untyped request is. Protocol's wire
  leaves these untyped members to the transport.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`
  as `api.SearchState[R]`. `state.SearchState` is gone; `SearchPipeline`
  holds an `api.SearchState`. Its own census is gone.
- **Breaking:** `Delivered` is generated from Protocol's
  `client/types/Delivered.json` as `api.Delivered[P]`; `xynolog.Delivered` is
  gone. It embeds no `Envelope`: `CorrelationId`, `Scope` and `UserId` are
  pointers, nil when the frame carries none, where `CorrelationID` and
  `Scope` were the embedded `Envelope`'s zero values and `UserID` the zero
  `UserId`. Its own census is gone.
- **Breaking:** `SessionFromKeptConfig` and `ResumeConfig` take `Validate
  *bool` in place of `SkipAskingWhoTokenIs bool`. Left nil, the session asks
  the gateway who its token is, as Protocol's `client/option-defaults.json`
  says (`keptSignInSessionFromKeptValidate`); `new(false)` tells it not to.
  A caller who left `SkipAskingWhoTokenIs` false changes nothing; one who set
  it true sets `Validate: new(false)`.
- The sign-in store holds each entry to the Required table's `SignIn`, as
  every SDK does: an entry with a fault as Protocol's `SignIn` states it, such
  as an empty access token (an `AccessToken` is at least one character), is no
  sign-in. It held an entry only to the members it lacked.
- Package `discovery` refuses a read that holds none of `DiscoveryRead`'s
  members, or a state that is none of `DiscoveryState`'s, where it panicked:
  `ParseDiscoveryDocument` returns `(api.DiscoveryState, error)`,
  `DiscoveryTransport.Read` returns `(api.DiscoveryRead, error)`, and
  `SubscribeDiscovery` is an `iter.Seq2[api.DiscoveryDiff, error]` that yields
  the error and stops.
- **Breaking:** `CacheState` is generated from Protocol's
  `client/types/CacheState.json` as `api.CacheState[V]`, the state of a live
  query of a `V`: `api.CacheStatePending[V]`, `api.CacheStateReady[V]`, whose
  `Value` is the value, or `api.CacheStateFailed[V]`, whose `Error` is the
  failure, where it was `Err`. Each says which state it is with
  `Discriminator()`, one of `api.CacheStatus`'s values. `xynolog.CacheState`,
  `Pending`, `Ready` and `Failed` are gone, and so is its census.
- **Breaking:** `JobEvent` is generated from Protocol's
  `client/types/JobEvent.json` as `api.JobEvent[C]`, `C` the delegating
  verb's completion, an `api.JobCompleteCommandMember`:
  `api.JobEventCreated[C]`, `api.JobEventProgress[C]`, `api.JobEventFailed[C]`,
  `api.JobEventRefused[C]` and `api.JobEventComplete[C]`, each saying its kind
  with `Discriminator()` and written as JSON as before. A refusal's `Data` is
  an `api.JobEventRefusedData`, whose `Channel` is the channel's name, where
  it was a `bus.Channel`. `xynolog.JobEvent`, `JobCreated`, `JobProgressed`,
  `JobAttemptFailed`, `JobRefused` and `JobCompleted` are gone, and so is its
  census. `Delegation[C]` takes an `api.JobCompleteCommandMember`, and its
  `Events` is an `iter.Seq2[api.JobEvent[C], error]`.
- **Breaking:** `Browse.ResourceRepresentationStream` and
  `ContentTransport.GetBinaryStream` return Protocol's
  `api.ResourceRepresentationStream`, whose `Stream` is an `api.ByteStream`,
  an `io.ReadCloser`. `xynolog.ContentStream` and its `Bytes` are gone.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec.Providers` is a
  `map[InferenceProvider]Provider`, and `ServiceTelemetryTelemetry.Sdk` is
  keyed by `ServiceTelemetryTelemetrySpansItemServicesItem`.
- Each `DiscoveryAbsentReason` constant says what it means, as
  `client/discovery-absent.json` says it.
- What browsing files, gathering a resource's context and searching for a
  match take for an option left out, and the knowledge base
  `xynologtest.NewTestSession` is with when its config names none, are
  generated from Protocol's `client/option-defaults.json`. The values are
  as they were.
- `xynologtest`'s tests check the knowledge base a test session that names
  none is with against that table's row, where they stated `"test-kb"` and
  `"Test KB"`.
- A schema a `$ref` names at a place within a file is one type, named where
  that place is stated, wherever it is referred to: the Archivist layout's
  trees are all `ArchivistLayoutEventStreamTree`, every error vocabulary
  whose codes state only their docs is `ErrorsCodesJob`, the SDK's telemetry
  instruments are `ServiceTelemetryTelemetryMetricsItemInstrument`, and the
  rest. The type each reference was given of its own
  (`ArchivistLayoutViewTree`, `ErrorsCodesSession`, …) is gone.
- An upload is an `api.PutBinaryRequest`, the type of Protocol's
  `client/types/PutBinaryRequest.json`, where it was the SDK's own
  `PutBinaryRequest`: `ContentTransport.PutBinary` and
  `YieldNamespace.Resource` take one, and `xynologtest.ContentCall.Put` is
  one. Its bytes are its `File`, where they were `Bytes`; `StorageURI`,
  `SourceAnnotationID`, `SourceResourceID` and `JobID` are `StorageUri`,
  `SourceAnnotationId`, `SourceResourceId` and `JobId`. A member it may leave
  out is a pointer, nil when it is left out: `Language`, `GenerationPrompt`
  and `CloneToken` are `*string`, `EntityTypes` is `*[]string`, and the ids
  are pointers to them. `Generator` is an `*api.OneOrMoreAgents`, one agent
  or several, where it was an `*api.Agent`. What an upload sends is as it
  was.
- A resource's bytes, read whole, are an `api.ResourceRepresentation`, the
  type of Protocol's `client/types/ResourceRepresentation.json`, where they
  were the SDK's own `Content`: `BrowseNamespace.ResourceRepresentation` and
  `ContentTransport.GetBinary` answer one, and its bytes are its `Data`, where
  they were `Bytes`. `xynologtest.InMemoryContent.Seed` takes one.
- `BrowseNamespace.Engines` is a `Cached[api.EnginesWithLimits]`, the type of
  Protocol's `client/types/EnginesWithLimits.json`, where it was of the SDK's
  own `EngineWithLimits`: an engine's `Engine` and `Jobs` are its own fields,
  where they were its `Entry`'s.
- A retry budget is `api.RetryBudget`, the type of Protocol's
  `client/RetryBudget.json`, where it was `RetryPolicy`:
  `TransportTiming.EmitRetry` is one, and `RetryWithBackoff` takes one. Its
  delays are whole milliseconds, `InitialDelayMs` and `MaxDelayMs`, as
  Protocol states them, where they were `time.Duration`s, `InitialDelay` and
  `MaxDelay`.
- `ResourceUpload.File` is an `api.Binary`, the type of Protocol's bytes held
  whole, which is `[]byte`.
- The keys a registry keeps what it keeps under, and the prefixes of the
  keys made per knowledge base, are generated from Protocol's
  `session/stored.json`, with the names and values they had
  (`registry.KnowledgeBasesKey`, `PendingAuthorizationKey`, …).
- The version of a kept query's document is generated from
  `session/stored.json` too, where `storage.go` stated it.
- A struct's fields are in the order its schema states its members, as in
  every SDK, where they were in the order of their names.
- A schema of an object that names no member and says nothing of others
  (`BrowseKbRequest`, `Runner`, `ResourceUnarchivedPayload`) is an empty
  struct, as in every SDK: the members a value carries beside are read past
  and not written back, where it was an alias of `map[string]any` that kept
  them.
- Every union says which member a value is: `Member` (in place of
  `ValueByDiscriminator`, which only a union told apart by a property had)
  reads it as the one member whose schema admits it. A value that no member
  admits is refused, said of the one member that names it by its kind and
  the values it states, where one does.
- A stream's place, and each place `CoupledBookmarks` keeps, is an id
  `LastEventIds` holds in its scope, read as the generated `api.LastEventIds`,
  in place of an id held to `PersistedEventId` by that schema's name.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- So is one in what the SDK reads beside a request's answer: the emit reply,
  the agent's `UserResponse`, a stored event, the job anchor, stored tabs and
  last-viewed, and a 429's `LimitRefusal`. Each takes the way it already had
  for what does not read. A last-viewed map that holds a null is not read,
  where the null was read as `""`.
- `GetAnnotationsResponse`'s `Motivation` carries Protocol's description of
  it. Protocol no longer allows it to be null: a null for it is refused as
  malformed.
- The element of an answer format (`WorkerAnswerFormatsFormatsItem`'s
  `element`) carries Protocol's description of it.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- `OpenResource` is `api.OpenResource`, the type Protocol states, in place of
  `registry.OpenResource`: its `Id` and `StorageUri` are spelled as Protocol
  spells them, and a media type or storage URI it does not know is nil.
- What is kept of a sign-in is `api.StoredSession`, in place of
  `HeldSignIn`: its `ClientId` is spelled as Protocol spells it, and an issuer
  with no revocation endpoint states none (nil).
- What a sign-in by a page redirect remembers is `api.PendingAuthorization`,
  in place of `PendingAuthorization`, and its issuer is
  `api.PendingAuthorizationIssuer`, in place of `IssuerEndpoints`, the types
  Protocol states: its `RedirectUri` and `KbId` are spelled as Protocol
  spells them, and an issuer with no device or revocation endpoint states
  none (nil). `Issuer.Discover` and `SignInWithDevice` give the issuer as
  that type, and `Bookmarks.Load` gives the places as `api.LastEventIds`.
- `Browse.Resources` takes `*api.BrowseResourcesRequest` and
  `Match.Resources` takes `*api.ResourceSearchFilters`, the types Protocol
  states, in place of `ResourceFilters`, which is gone: nil states none. A
  limit stated as zero is now sent as zero.
- A union's member interface is exported (`api.MarkJobParamsMember`,
  `api.ConformanceDriverLineMember`, …), so a function can take any member
  of a union. Its marker method is still unexported: no other type joins it.
- `Job.PollUntilComplete` takes `*api.JobPollOptions` in place of its `every`
  and `within` durations; a wait left out (nil, or the options nil) is the
  client's timing.
- `Job.Claim` takes `api.ClaimOptions`: the filters it accepts, and any of its
  four waits in place of the client's timing.
- A worker's claims give the types Protocol states, in place of the
  package's own: `api.ClaimRefusal` (in place of `ClaimRefusal`; a
  `*api.ClaimRefusal` is the error the claims give), `api.WorkerVitals` and
  `api.WorkerActiveJob` (in place of `WorkerVitals` and `ActiveJob`),
  `api.HeldJobStall` (in place of `HeldJobStall`) and `api.JobFailure` (in
  place of `JobFailure`), which `HeldJob.Fail` takes. A stamp is the RFC 3339
  text the wire carries, in UTC to the millisecond, where it was a
  `time.Time`; a vitals stamp that has not happened is nil, where it was the
  zero time. A stall's silence and threshold are `SilentForMs` and
  `ThresholdMs`, whole milliseconds, in place of `SilentFor` and `Threshold`.
  A failure's `CompletedUnits` and `UnitCursors` are pointers, nil when it
  states none, as `api.JobFailCommand`'s are.
- A refused frame is an `*api.FrameRefusal`, the type of Protocol's
  `client/types/FrameRefusal.json`, in place of the package's own
  `FrameRefusal`: it is the error a channel's readers are given in the
  frame's place, and what `FrameSink.DeliverRefusal`,
  `ReplyRouter.RouteRefusal` and `PendingReply.Refused` take and give. Its
  `Channel` is the channel's name as text, where it was a `bus.Channel`. Its
  scope and correlation id are `Scope` and `CorrelationId`, nil when it names
  none, in place of its embedded `Envelope`. Its `Payload` is the frame's
  payload as it came, a `json.RawMessage`, nil when it carried none.
- A trace is `api.TraceCarrier`, the type Protocol states, in place of
  `TraceContext`, which is gone: `Frame.Trace` and `Delivered.Trace` are a
  `*api.TraceCarrier`, nil for none, where they were the zero
  `TraceContext`, and `Continuing` takes one. `HeldJob.Trace` is an
  `api.TraceCarrier`: a held job always states a trace (protocol#145). A trace with no tracestate has a nil
  `Tracestate`, where it was "".
- A held job's members as its claim handed it (`JobId`, `JobType`,
  `ResourceId`, `Params`, `CompletedUnits`, `UnitCursors`, `RetryCount` and
  `MaxRetries`) are `HeldJobRecordMembers`, generated from
  `api.HeldJobRecord`, which `HeldJob` embeds. `HeldJob.Record` is the whole
  record.
- `api.KbPlacement` replaces `api.DiscoveredKBPlacement`, `api.RootPlacement`,
  `api.KnowledgeBaseStatusPlacement` and `api.TargetKind`, and
  `api.InferenceProvider` replaces `api.EngineProvider`: Protocol states each
  once.
- A resource's representation is held to the whole of its schema when it is
  read, not to its media type alone.
- `HeldJob.Checkpoint` takes `api.JobCheckpoint`, the type Protocol states,
  in place of its units and cursors: `Checkpoint(ctx, checkpoint
  api.JobCheckpoint)` where it was `Checkpoint(ctx, completedUnits []string,
  unitCursors map[string]api.UnitCursor)`. `HeldJob.Cancel` takes
  `api.JobReached` likewise: `Cancel(ctx, reached api.JobReached)` where it
  was `Cancel(ctx, completedUnits []string, unitCursors
  map[string]api.UnitCursor)`; `api.JobReached{}` states nothing reached.
- A frame's trace is read as `api.TraceCarrier` by the required table: one
  the table refuses, such as one whose tracestate is empty, is no trace, and
  is still taken off the payload.
- A default the service owns is no longer sent when the caller leaves it
  out, and the service's own applies (protocol#109): `Browse.Resources` and
  `Match.Resources` no longer send `limit` 100 and `offset` 0,
  `Gather.Annotation` no longer sends `contextWindow` 2000 (nor `options`
  when every option is nil), and `Match.Search` no longer sends
  `useSemanticScoring` true. A stated value is sent as stated, and a list or
  a search stating a limit of 100 is no longer the one stating none.
- `StateDir` takes Protocol's `api.System` (`api.SystemMacos`,
  `api.SystemWindows`, `api.SystemOther`), where the package declared its own
  `System`.
- The discovery types are Protocol's (protocol#126), in `api`, where they
  were hand-written in `discovery`: `ParseDiscoveryDocument` gives an
  `api.DiscoveryState`, `DiscoveryTransport.Read` an `api.DiscoveryRead`, and
  `SubscribeDiscovery` each `api.DiscoveryDiff`. A state and a read are
  unions, made with `From` and read with `Member`: a state holds an
  `api.DiscoveryAbsent` or an `api.DiscoveryManaged`, and a read either or an
  `api.DiscoveryUnchanged`.
  `discovery.Absent`, `Managed`, `Unchanged`, `DiscoveryState`,
  `DiscoveryRead` and `DiscoveryDiff` are removed. An absent's `Diagnostic`
  is a `*string`, nil when there is no more to say, and a managed's entries
  are `Kbs`.
- `api.DiscoveryAbsentReason` is the generated client type
  (`client/types/DiscoveryAbsentReason.json`), with a `Valid` method; its
  values keep their names.
- `api.UploadProgressStarted`, `api.UploadProgressProgress` and
  `api.ConformanceDriverLineProgressProgress` state `TotalBytes` as an
  `*int`: a source of unstated length states none. Every upload today holds
  its bytes whole, and states its total.
- `api.StoredSession`'s `Access` is an `api.AccessToken`, which is a `string`.
- A caller sets only the timing Protocol's `client/timing.json` lets one set.
  `Timing` and `DefaultTiming()` are removed for two records of those rows:
  `ClientTiming` (`BusRequestTimeout`, `InvalidationWindow`, `JobSilence`,
  `JobStatusPoll`), whose values `DefaultClientTiming()` gives, and
  `TransportTiming` (`EmitRetry`, `HttpRequestTimeout`, `StreamOpenTimeout`,
  `Reconnect`, `Linger`, `SeenEventIdsCount`, `LazyRemove`), whose values
  `DefaultTransportTiming()` gives. Every other timing is the table's, and
  nothing sets it; a claim's and a job poll's waits are stated in
  `api.ClaimOptions` and `api.JobPollOptions`, as before.
- `ClientConfig.Timing` and `xynologtest.TestClientConfig.Timing` are a
  `ClientTiming`; `HTTPTransportConfig.Timing`, `Issuer.Timing`,
  `AgentConfig.Timing`, `SessionConfig.Timing` and `ResumeConfig.Timing` are a
  `TransportTiming`. `SessionFromKeptConfig` and `registry.HttpSessionFactory`
  take a `ClientTiming` and a `TransportTiming`, in members of those names,
  where they took `Timing`.
- `DescribeConnection` takes a `ClientTiming` and a `TransportTiming` where it
  took a `Timing`: `DescribeConnection(ctx, target, access, client,
  clientTiming, transportTiming, random)`. `registry.CompleteSignIn` takes the
  `ClientTiming` of the client it asks the knowledge base with, as a last
  argument.
- `RenewalDelay` and `RefreshDelay` take no timing: `RenewalDelay(lifetime,
  remaining)` and `RefreshDelay(token, now)`.
- `NewCache` takes no save wait: a cache saves `saveDebounceMs` after its
  values last changed.
- `NewStoragePersister` takes no size: `NewStoragePersister(storage, key)`. A
  document larger than `maxStoredBytesCount` loses the entries that have gone
  longest without a new value, until it fits.
- `state.HoverDelay` and `state.SearchDebounce` hold the table's
  `hoverDelayMs` and `searchDebounceMs`, which `DefaultTiming()` held:
  `state.NewHoverDwell` and `state.NewSearchPipeline` take the delay and the
  debounce their caller states.
- `discovery.DiscoveryInterval` is a constant, where it was a variable.
- `JWTBearer` and `AssertionLifetimeSeconds` are generated from Protocol's
  `session/client-assertion-cases.json`. Their values are unchanged.
- A request to the gateway that got no answer reaches it only as often as the
  SDK sends it. `net/http` sent a GET, and a request that carries an
  `Idempotency-Key`, again by itself when a connection it reused closed
  before any answer, so a read, a session's ask of who its token is, an
  agent's naming request and an emit reached the gateway once more than
  Protocol counts. Each is now made with a body `net/http` cannot make again;
  a GET's is empty and sent as none.
- An issuer's documents and a launcher's discovery document are asked once:
  `net/http` sent a GET of either again by itself when a connection it
  reused closed before any answer. `Issuer` and `discovery.HttpDiscovery`
  send each request through the caller's client with a transport that hands
  `net/http` a body it cannot make again, so the client still follows the
  redirects it follows, a 307 and a 308 among them. The wire is unchanged.
- The job-follow, cache-refresh, live-query and claims tests that waited on
  the wall clock run on testing/synctest's clock: each wait ends at the
  instant it is due, and a settle waits until every goroutine is blocked.
  They slept for set times, which a loaded host could outlast. The test of
  an upload cancelled while its connection is stalled waits on the gateway's
  stall, not on its source going quiet, and holds no bound on what the
  source gave: how much the HTTP stack takes before it blocks is the host's.
- The corpus walk holds each number written back to the text it was read
  as, the text the corpora state it in being the one every SDK writes:
  `0.5` read is `0.5` written, not `0.50`. It compared a number with a
  fraction by value.
- **Breaking:** every JSON text the SDK writes holding a number of its own
  writes it as protocol#153 states, by `WireJSON`, the SDK's one writer of
  a JSON number, which is new and public. What is published on the client's own
  bus (`Publish`), a cache's kept document (`StoragePersister`), a request's
  body, an upload's JSON fields, the bus log's payloads, what
  `xynologtest.FaultyTransport` records of an emit and the conformance
  drivers' lines each wrote negative zero `-0`, where they write `0`; a kept
  document holding one is written anew. Tests hold every case of the table
  on `WireJSON` and on a kept document. The registry's stored values and
  the bookmarks hold no double, and are written as they were.
- **Breaking:** the sign-in store (`tokens.json`) is written in the one
  layout every SDK writes it in, byte for byte, the text Protocol states
  (protocol#160): every object's members sorted by key at every depth, by
  UTF-16 code unit as RFC 8785 sorts them, those of a member that is not a
  sign-in among them; each number by `WireJSON` (`1.0` is `1`, `-0` is `0`); two
  spaces of indentation, a member written `"key": value`, an empty object
  `{}` and an empty array `[]`; each string escaped as `JSON.stringify`
  escapes one, so `<`, `>`, `&`, U+2028 and U+2029 are written as they are,
  where encoding/json writes each of the last two as a `\u` escape; and one
  newline at the end. A sign-in's members were written in the order `SignIn`
  declares them, and a member that is not a sign-in as it was read, its
  members in their order and its numbers as they were spelled. The store's
  tests run Protocol's `layout` table: the text written for each document,
  and each file the store never writes over.
- **Breaking:** a read of the sign-in store (`tokens.json`) that holds,
  anywhere, a number no double holds (`1e400`) fails, as a read of a file
  that is not a JSON object does (protocol#168): `SignIn`, `SignIns`, an
  entry's `Held` and the read inside `Forget`, `Keep` and `Renewed` each
  return the error. Such a file was read, the number kept as its text, and
  only a write refused it. The layout table's runner reads each file the
  store never writes over, and that read fails.
- **Breaking:** a NaN or an infinity, which JSON has no text for, is refused
  wherever the SDK writes JSON, as RFC 8785 refuses one. encoding/json
  refuses one, as `WireJSON` does by it, so an emit or a request carrying
  one, in a named member or an open payload, was already refused as a
  payload that does not encode, a `*TransportError` coded error.
  `StoragePersister.Save` dropped an entry whose key or value does not
  encode, one holding a NaN or an infinity among them, and kept the rest
  without a word; it now refuses the save with the writer's error and keeps
  nothing, so one such value leaves the whole document unkept, the save
  owed and the refusal told to the cache's handler. The call that puts such
  a value in refuses it first: `Cache.Set` and `Cache.Patch` return an
  `error`, where they returned nothing, and a cache that keeps its values
  (one made with a persister) answers a key or value `WireJSON` refuses with
  that refusal and is left as it was, where it took the value and the
  refusal reached only the background save's log line. A cache that keeps
  nothing writes no JSON, and takes any value. The bus log writes no line
  of such a payload (see Fixed). A test holds the refusal on a typed emit,
  an open payload, a kept value and a value put in a kept cache.

### Fixed

- An `api.Binary` with no bytes, nil among them, is written as the empty text,
  where it was written `null`: a `Binary` is the standard base64 of its bytes,
  padded, as Protocol's `json/binary-cases.json` states, which every SDK runs.
- `xynologtest.FaultyTransport` marks each frame it carries as the SDK's
  transport does (`Received`), and delivers it in the trace that returns. A
  reply, sent in no trace, is in the trace its arrival began when the
  installed tracer records it, so a job held over the double is in that
  trace, and a parent-based sampler records what is done for it. It was
  delivered in no trace, and the job held in an unsampled one of its own.
- The bus log writes no line of a payload that does not encode. An emit's
  payload is written before its `EMIT` line, so one that does not encode is
  refused with no line, where the line was written first. A read's line
  shows its resource as the text its path asks for, so the zero
  `ResourceId`, which `WireJSON` refuses, is written `""`. A received
  frame's payload holding a number past the greatest double, which a `RECV`
  line said as `(a payload that is not JSON: …)`, is refused by the stream
  and has no line. `(a payload that is not JSON: …)` is gone.

## 0.8.1

### Added

- Examples on pkg.go.dev: a client over the HTTP transport, an agent
  signed in at its issuer, and a resource's text read over `xynologtest`'s
  doubles.

### Changed

- The module requires Go 1.26, not 1.27.
- The README is pkg.go.dev's page for the module: it says what the SDK is,
  how to install it and take releases up to the next minor, and then shows a
  first program before signing in and the eight verbs. How the SDK itself is
  regenerated and checked moves to CONTRIBUTING.md, which the README's last
  line links to.
- The README links to the repository's files at the release's tag, so its
  links resolve on pkg.go.dev and show the files as of the release.
