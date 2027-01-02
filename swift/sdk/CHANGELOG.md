# Changelog

The changes to the Xynolog SDK for Swift, release by release. A release's
version is the SDK's, the same in all nine languages. The latest section is
the coming release's, and gathers its changes as they land.

## 0.8.6

### Changed

- **Breaking:** a file of a resource always has its checksum (protocol#350). Of
  a `Representation`, its `checksum` is no optional, and its initializer needs
  it.
- **Breaking:** `archivistLayout` states every kind of file there is in a
  knowledge base's folder, as `files`: where it is, how it is written, the
  schema it keeps to, and who writes it (protocol#343). Its project file and
  the files that had a table of their own, `chosenFiles`, are among them. A
  log's place is its `directory`, where it was its `path`, and `stackDirectory`
  is where the stack's documents are. What the Archivist makes again from the
  record is a table of its own, `archivistDerived`.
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
  rules (protocol#351). `stewardRules` has `definitions`: each word that is
  defined, and each way for it to be so. `stewardWords` has `facts`, the words
  that need code of their own, where it had `predicates`. A part of a rule is a
  `StewardRulePart`, whose word is any there is.
- **Breaking:** a `Transport` has `bridgeInto(_:)`, by which a client hands it
  its own bus. A transport of a program's own gives the bus each frame it
  delivers, and each refusal, by `EventBus.receive(_:)`, which is now public,
  and a request's reply before it answers the request.
- The launcher's control API is described as it is now (protocol#356), and no
  type changed. Of an `ErrorData`, `mayStillRun` is there for every
  `control.cancelled`, not for a cancelled `stack.start` alone, and tells
  whether the operation had begun.

### Fixed

- A client's own bus is given a reply before the request that awaits it has it,
  over `HttpTransport` and over `ScriptedTransport`. What a program published
  as soon as its request was answered could be heard before the reply.

## 0.8.5

### Added

- `ResourceOrigin`: the address a resource came from (`address`, an absolute
  URI) and how that address was learned (`learned`, the new `OriginLearned`:
  `.given`, `.read` or `.stated`). An upload states one as
  `PutBinaryRequest.originatedFrom`, and its form carries it as JSON text in
  the field `originatedFrom`. One that states none sends no such field
  (Protocol c307272, protocol#267).
- The sdk conformance driver's `put` takes `originatedFrom`, an object, for
  Protocol's `sdk/wire/content-upload`.
- A job is for anyone, and has a holder (protocol#328). Whoever asks may name
  the one who is to do it, somebody takes it, and only they can end it.
  `job.create` asks for a job, a `JobDescription`, `askedOf` somebody or of
  anybody, and answers with the job, which its caller need not follow.
  `job.take` takes one that waits, and `job.complete` and `job.release` end the
  attempt of whoever holds it. Each is answered with whether it was `accepted`
  and the `job` as it stands, so somebody who comes too late is told who has it,
  and nothing fails.
- `job.workers`: the accounts whose programs take jobs, and what each of their
  workers accepts. `browse.profiles(dids:)`: everybody a knowledge base knows by
  name, or those of some DIDs, for whoever is to ask somebody by name.
- `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText` take
  `askedOf`, whom the job is asked of, and ask anybody without one.
- `Worker`: one of the things a program runs that take jobs, with the id it was
  made with, what it `accepts`, and its `engine` and `limits` where it has them.
  A program makes each once, when it starts, and gives it to `job.claim` of
  whatever client it has. So the job in hand, and an end that was not answered,
  outlive a client that is replaced. A client tells the queue which workers it
  runs before any of them claims, and again when that changes, and ends what a
  killed run of the program left.
- A held job is given back with `release`, with the units it reached: it waits
  for somebody again, and no try is spent.
- What was made for a job, by the record and by nobody's word: the `made` of a
  `Job` that ended, a `JobMade`, which counts the annotations or names the
  resource or the text.
- `jobDescription(_:)`: what a job asks for, read from the job, a `JobRequest`.
- A resource's scope carries the recorded cancellation of a job,
  `job:cancelled`, a `JobCancelledPayload` (protocol#273), and that a job was
  given back, `job:released`, a `JobReleasedPayload` (protocol#328).
- `JobsStateUnit`: every job of a knowledge base, or of one of its resources,
  as one `JobsState` a program reads and watches: this client's own and
  everyone else's, the open ones and each that ended in the last day
  (protocol#290). It lists them each time the stream opens and takes each
  change as the dispatcher announces it.
- `job.list`: one page of the jobs a knowledge base's queue has, or of one
  resource's, oldest first, the ended among them (protocol#274 and
  protocol#290). Its `JobListRequest` states a `limit`, 1 to 200, and the place
  the page begins `after`: the `next` of the page before. A page with no `next`
  is the last.
- `job.announce`: every `job:announce`, a job as the queue has it after a
  change, or the id of one the queue has let go of (protocol#290).
- A job's `metadata` has a `revision`, which each change of the job raises, and
  the `params` of a job of one annotation name it, as `annotationId`
  (protocol#290).
- Who asked for a stop, and when: `cancelRequested` of a `JobRunning` and of a
  job that ended after it was asked for, a `JobStopRequested` (protocol#273,
  protocol#276 and protocol#328).
- `SpecificResource` has a `selector`: the passage of its source it names, as a
  generation's citation states it (protocol#271).
- `workerGenerationChoices`: the tasks and the structures a generation can be
  asked for, each with the label a client offers it by (protocol#272).
- A resource can hold several files, and each one's `rel` says what it is for.
  An upload brings further files as `PutBinaryRequest.representations`, each a
  `PutRepresentationRequest`: its `file`, `format`, `rel`, `storageUri` and
  `language`. Its progress is one count over all its files, whose total is
  their sum, and is absent when a source states no length.
- `yield.representation(resourceId:data:)`, and `putRepresentation` of a
  `ContentTransport`, add a file to a resource that exists. The `rel` of one
  is an `AddedRepresentationRole`, which has no `.display`. The upload reports
  its progress as a resource's does, and answers an
  `AddRepresentationResponse`, the representation as it is stored.
- `browse.resourceRepresentation` and `browse.resourceRepresentationStream`,
  and `getBinary` and `getBinaryStream` of a `ContentTransport`, take a
  `checksum`: the representation to read. Without one they read the display. The
  bus log's line of a read by checksum states the checksum.
- `primaryRepresentation(_:)`, `primaryMediaType(_:)` and
  `resourceEntityTypes(_:)` read a `ResourceDescriptor`: its display, the
  display's media type, and the entity types it states. They were internal, so
  an app that shows a resource wrote the rule of its display itself.
- The media type `application/vnd.apple.drawing`.
- The sdk conformance driver's `put` and `upload` take `representations`, a
  list of further files, each with its `bytes`, `format`, `rel`, `storageUri`
  and `language`.
- `ServiceStatus` has a `container`, a `ServiceContainer`: the container a
  service runs in, by its name, the image it was started from, the most memory
  it may use and when it was started (protocol#281).
- The service texts gain a function for each answer the Archivist gives a file
  added to a resource, such as `archivistMessagesHttpRepresentationPlaceTaken`,
  and for its refusal of new content sent to another place than the display's
  (protocol#277).
- `Instrument` (protocol#279): one thing an act was done with, such as a model,
  a text extractor, an application or a pen. It has a `name`, and may have a
  `provider`, a `version` and `settings`: numbers, texts, and true or false,
  under names of the writer's choosing. It is the caller's own word, which the
  knowledge base records beside who acted, and never checks. An `Annotation`, a
  `ResourceDescriptor` and a `Representation` have the `instrument` of the act
  that made them, and a `StoredEventResponse` its own. `OpenTelemetrySdk` has an
  `Instrument` too: a file that imports both says which it means, as
  `Xynolog.Instrument` or `OpenTelemetrySdk.Instrument`.
- The calls that record something take an `instrument`, last and optional:
  `frame.addEntityType`, `frame.addEntityTypes`, `frame.addTagSchema`,
  `mark.annotation`, `mark.delete`, `mark.archive`, `mark.unarchive`,
  `mark.updateEntityTypes` and `bind.body`, and a held job's `commit`,
  `complete` and `fail`. An upload states one as `PutBinaryRequest.instrument`,
  each further file its own as `PutRepresentationRequest.instrument`, and a
  clone as `CreateFromTokenOptions.instrument`. Each call says its own, and none
  is kept for the next. A failure the SDK says of itself carries none.
- The sdk conformance driver's `put` and `upload` take an `instrument`, and so
  does each of their `representations`. The worker conformance driver's
  `commit`, `complete` and `fail` take one.
- `PrincipalDid` (protocol#296): the DID of a person or of an agent, a kind of
  id of its own, which `PrincipalDid(_:)` makes.
- `ArchivistStreamName` (protocol#296): what a log of a knowledge base's record
  is called: `resources/` and a resource's id, `vocabulary`, or `principals/`
  and the DID of a person or an agent. The Archivist's routes gain those that
  read the last two, `GET /events/vocabulary` and
  `GET /events/principals/{principalDid}`.
- The SDK gains a function for the Archivist's refusal to start over an event
  file that is in no log, `archivistMessagesBootMisplacedEvents`, and those for
  what its two new routes refuse (protocol#296).
- The sdk conformance driver adds to a vocabulary through a running gateway, as
  `addEntityType`, `addEntityTypes` and `addTagSchema`, for Protocol's
  `sdk/live/vocabulary-added`.
- The sdk conformance driver takes `put-representation`, a file added to a
  resource, and its `get` and `get-stream` a `checksum`, for Protocol's
  `sdk/wire/content-add-representation`, `sdk/wire/representation-answer-lost`
  and `sdk/wire/representation-refused` (protocol#301).
  `ConformanceStepBackendBackend` gains `added`.
- The SDK gains a function for the path of a directory that the Archivist's
  storage cannot flush, which the Archivist logs when it starts,
  `archivistMessagesLoggedDirectoryNotFlushedFieldsDirectory` (protocol#300).
- Conversations are kept in the knowledge base (protocol#303). A conversation
  is turns, each naming the one it comes after, and each turn's message is a
  resource. `yield.message` uploads one as a turn, `yield.turn` makes a resource
  the knowledge base has a turn, and `mark.nameConversation` names the
  conversation. Their ids are kinds of their own, `ConversationId`, `TurnId`,
  `RunId` and `CallId`, and the caller makes them.
- `XynologClient.conversation`, a `ConversationNamespaceProtocol`: what is
  recorded of a model run over a conversation (protocol#303). `startRun` says
  what the model is given and shown, `callTools` each tool it calls, with its
  arguments, a `ToolArguments` of any JSON, `returnTool` what came of one, and
  `endRun` that the run ended with no answer. `yield.givenText` keeps a text a
  model is given, its instructions or the definitions of its tools: the same
  text is one resource.
- `browse.conversations`, `browse.conversation` and `browse.conversationRun`:
  live queries of the conversations a knowledge base has, of one, as a
  `Conversation`, and of one run over it, as a `ConversationRunDetail`
  (protocol#303). They are asked again when a turn is added, a conversation is
  named, and a run starts or ends.
- `ResourceDescriptor` and `ResourceCreatedPayload` have a `madeAs`, which says
  that a resource was made as a `message`, as `instructions` or as
  `tool-definitions`, and `browse.resources` takes `madeForConversation`, which
  admits those alone, or none of them (protocol#303).
- A `GatewayRoute` says whether an operation takes an `Idempotency-Key`, as
  `keyed`.
- The sdk conformance driver takes `put-message`, `put-given-text`,
  `conversation` and `conversation-run`, and observes the three queries.
- `GatewayMediaTokenClaims` has the `checksum` of the file a media token opens,
  a `GatewayMediaTokenClaimsChecksum`, and the SDK gains a function for it,
  `gatewayMediaTokenClaimsChecksum` (protocol#314).
- `GatewayQueryParameter` names the query parameter a media token goes in, as
  `mediaToken` (protocol#314).
- `channelFacts`: every channel's `ChannelFacts`, by its name. A channel's facts
  are what its payload is (`shape`, a `ChannelShape`), the schema a payload
  emitted on it is validated against (`validate`), its `kind`, `audience` and
  `effect`, whether it never crosses the wire (`inProcess`), who may emit it
  (`mayEmit`), whether its emitter may say what they did it with (`instrument`),
  how it is delivered (`delivery`), and the stamps its payload's schema declares
  (`stamps`). An event of the record's `shape`, a `ChannelShape.storedEvent`,
  gives its `RecordStream`: what the stream it is in is of (`kind`), and the
  member of the event that says which one (`namedBy`). What is absent is nil.
- `Channels.markCommit`, `Channels.weaveApplied` and `Channels.busResumeGap` say
  what the bus registry says of them.
- `yield.anchoredText`, and `ContentTransport.putAnchoredText`: the text of a
  file whose bytes are not its text, such as a PDF, with the place of each word,
  added as one of its resource's files (protocol#307). A
  `PutAnchoredTextRequest` says which bytes it was read from, as
  `contentChecksum`, and, where those have a text already, which one it
  `replaces`. A `Representation` has a `contentChecksum`, which says of an
  anchored text what it was read from.
- `yield.delegateAnchoredText`: asks a worker to read a file for its text, and
  follows the job (protocol#308). Its result, an `AnchoredTextJobDone`, says
  what became of the text.
- `unpackAnchoredText`: the text and the place of each word that such a file
  holds, or the decline that says why there is none.
- `textUnder`: the text under a rectangle on a page, for the quote of an
  annotation drawn there. It refuses a text with an item outside it, as
  `annotationOfSpan` does.
- `pdfFragment` and `pdfRectangle`: the `FragmentSelector` that holds a rectangle
  on a page of a PDF, and the rectangle one holds, or nil (protocol#329). A
  rectangle that no reader would find is an `InvalidRectangle`.
- `mediaFragment` and `mediaPart`: the `FragmentSelector` that holds a span of a
  recording, in seconds, and the part of a recording one finds, a `MediaPart`:
  its `start`, its `end`, and the `region` of a video's picture where the
  selector states one (protocol#284). Each is nil where there is no such span.
- `Operations.jobAsk`, by which a service has the queue hold a job that a rule
  asks for, and `JobRule`, the rule: a job's `metadata`, its assignment and its
  end name it where nobody asked for the job (protocol#311). `serviceTables`
  gains what the service that asks goes by: `stewardFollowed`, `stewardRules`
  and `stewardWords`.
- A function for each refusal of an anchored text, such as
  `archivistMessagesHttpRepresentationTextReplaced`, and for what a worker says
  of a file it reads.
- `Timings.readerTimeoutMs`, how long what reads a file for a worker may take
  over one page, and `Timings.maxGeneratedBytesCount`, how large a file a worker
  makes may be (protocol#308).
- The sdk conformance drivers take `put-anchored-text` and `anchoredText`, for
  Protocol's `sdk/wire/content-add-anchored-text` and
  `sdk/live/anchored-text-read`.
- The launcher's control API has eight more methods, for the workers of a
  machine (protocol#295). `Control.workersList`, `Control.workersAdd`,
  `Control.workersRemove`, `Control.workersGive` and `Control.workersWithdraw`
  are for the workers this machine runs: each is a `MachineWorker`, which can
  be added, removed, and switched on or off for one knowledge base.
  `Control.identityWorkersList`, `Control.identityWorkersGrant` and
  `Control.identityWorkersRevoke` are for the workers that other people run and
  one knowledge base lets in, each an `IdentityWorker`.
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
  names it, as `folder`, and says where its project file and its stack's
  documents are, as `projectFile` and `stack`. `archivistLayoutStackInference`
  gives the place of an Inference document by its name.
- **Breaking:** a knowledge base keeps a resource's events and the texts read
  from its files in one folder, the resource's own.
  `archivistLayoutStreamsResourcePath` and
  `archivistLayoutChosenFilesAnchoredTextPath` give the paths.
- **Breaking:** `ProtocolData`, `ProtocolDataFault` and the types they read
  Protocol's test tables as are gone from the package: only tests read
  Protocol's printed tree. The tests of Xynolog's own repositories read it
  through `XynologProtocolData`, a package that is only in the SDK's artifact
  bundle and that no release publishes. An application compiles about 22,000
  lines fewer. The types of the tables the SDK carries stay.
- **Breaking:** Protocol c307272 (protocol#267):
  `ResourceDescriptor.originatedFrom` and `ScoredResource.originatedFrom` are
  a `ResourceOrigin`, where each was a `String` that no released service
  wrote. A reader built on an SDK of 0.8.4 or earlier refuses a reply that
  holds one. `YieldCreateCommand` and `ResourceCreatedPayload` gain the same
  member, nil unless it is stated.
- **Breaking:** a job's status is the job as the queue holds it (protocol#268):
  `job.status` gives a `Job`, where it gave a `JobStatusResponse`, which is
  gone. Its case is the state it is in, such as `.jobComplete`, a
  `JobComplete`. It states its `metadata`, with its id, type, requester and
  creation time, and its `params`. The answer of a dispatcher that gives the
  old shape is refused, and a follower that asks one for a job's status ends
  with `error`.
- **Breaking:** a `YieldJobDone` states its `citations`, those made, and its
  `citationsDropped`, those the model wrote that were not (protocol#271), and
  its initializer takes both. A worker that completes a `yield` job states
  both, and a completion without them is refused.
- **Breaking:** the `rel` of a `Representation` says only what it is for:
  `.original` and `.derived` are gone, and `.display`, `.source` and
  `.anchoredText` are new. A resource's primary representation is its display,
  wherever the list holds it, where it was the first; a resource with no
  display has none, and nothing stands in for it. `yield.createFromToken`
  takes its format from it, and a tab check its `mediaType`. An SDK of this
  version refuses a resource with a representation that a service still calls
  `original`, and an SDK of 0.8.4 or earlier refuses every resource whose
  display says `display`.
- **Breaking:** the `memory` of a stack document's `ResourcesLimits` is a
  `MemoryLimit`, where it was a `String` (protocol#281).
- The live queries that show a resource, `browse.resource`, `browse.resources`
  and `match.resources`, ask again on `yield:representation-added` and
  `yield:representation-removed`: when a file is added to it or removed.
- **Breaking:** a type of your own that conforms to `ContentTransport` must
  have `putRepresentation(resource:request:)`, and its `getBinary` and
  `getBinaryStream` take a `checksum`, nil for the display.
- **Breaking:** `Upload` is generic over what it answers: `putBinary` and
  `yield.resource` give an `Upload<CreateResourceResponse>`.
- **Breaking:** `UploadField` is gone. `ResourceUploadField` names the fields
  of a resource's form, and `RepresentationUploadField` those of an added
  file's.
- **Breaking:** a type of your own that conforms to `JobNamespaceProtocol` must
  have what `job` has gained: `announce`, `list`, `create`, `take`, `complete`,
  `release` and `workers`. A `switch` that names every case
  of `ChannelName`, `ScopedChannelName`, `UnscopedChannelName` or
  `OperationName` must name the new channels'.
- **Breaking:** a `Delegation` gives the job itself (protocol#328): a `Job` each
  time the queue has changed it, as it was asked for first, and, from
  `completed()`, the `JobComplete`. It gave a `JobEvent` for each frame a worker
  sent. A job that waits again after a failure is given as that, with its
  `lastAttempt`, and a job that failed or was cancelled is given before the
  follower fails with it. A follower gives up on no job by itself: whoever has
  it may be a person. So `yield.delegate` takes no `stallDeadlineMs`.
- **Breaking:** `job.claim(_:options:)` takes a `Worker`, and `ClaimOptions`
  holds waits alone. It took what the worker accepts (protocol#328).
- **Breaking:** a held job has no `start`: claiming it is what starts it. Its
  `complete` and `fail` return a `JobReply` once the queue has answered, and say
  the end again until it does, where they returned once it was sent. A held job
  has no `cancel`: asked to stop, it says `release`. Its `annotationId` is gone,
  and `cancelled` turns true as well when the queue no longer has the job held in
  this attempt (protocol#328).
- **Breaking:** a worker that stops gives its job back, so the job waits for
  somebody again and has spent no try. It failed it. One whose last reference
  goes with no end said is failed (protocol#328).
- **Breaking:** `job.cancel`, which takes an `instrument`, answers with a
  `JobReply` (protocol#328).
- **Breaking:** a `MarkJobDone` states what was `found` and not what was
  `persisted`, and a `YieldJobDone` names no resource: the job's `made` says
  what the record has (protocol#328).
- **Breaking:** the event of the end of a job says who held it and in which
  attempt, and `instrument` is what the holder says of the end alone. The
  command that creates an annotation or uploads a file for a job names the
  `attempt` beside the `jobId` (protocol#328).
- **Breaking:** `mark.annotation` takes a `MarkAnnotationRequest`, which has what
  a `CreateAnnotationRequest` has, and the `jobId` and the `attempt` of the job
  the annotation is for, where it is for one (protocol#332).
- **Breaking:** a `MarkStateUnit` and a `YieldStateUnit` hold the `job` as it
  stands, which `dismissJob` lets go of, in place of its id, its progress and
  its outcome, and `requestDelegate` and `generate` take `askedOf`
  (protocol#328).
- **Breaking:** `BusRequestErrorCode` has `busNotRegistered`, of a claim by a
  worker the queue was not told of, and no `busUnauthorized`: no account is
  refused a claim for what it is (protocol#328).
- **Breaking:** an `EngineEntry` and an `EngineWithLimits` have no `jobs`:
  `job.workers` says what each worker accepts (protocol#328).
- **Breaking:** a held job that commits is not stalled: a commit is activity, as
  a progress report and a checkpoint are (protocol#328).
- The conformance drivers run what Protocol's suites ask of a worker, of whoever
  holds a job and of whoever follows one (protocol#328).
- **Breaking:** a held job sends a batch again when nobody answers its commit
  (protocol#302), where it asked the record whether the batch's last annotation
  was there. `commit` does so for up to twice `markCommitTimeoutMs`, two minutes
  unless a worker states another, and then throws the failure of its last
  sending. An answer that cannot be read is no longer a yes: after a
  `mark:commit-ok` that is not its channel's the batch is sent again, once.
  `complete`, `fail`, `release` and the claims' `stop` end a commit that waits
  for the record, which fails as `busClosed`, where they waited behind it. The
  job's other messages no longer wait behind one either. `ClaimOptions` has a
  new `markCommitAgainMs`, how long a commit waits to send its batch again after
  any failure but a timeout, which is followed at once.
  `DurabilityEvidence` is gone, and the `durability` of a completion and of a
  failure with it. `jobCommitChannels` names the replies of
  `mark:commit` alone: a worker that asks for an annotation names the replies of
  `browse:annotation-requested` itself.
- **Breaking:** `extensionForMediaType` and `storageFileName` answer `nil` for a
  media type the registry has no row for, where they answered `.dat`, which no
  row states, or a name that ended in it. A caller that must name content of any
  type gives the extension itself.
- GIF, WebP, SVG, BMP, TIFF and ICO are viewed and annotated as PNG and JPEG are
  (Protocol 9068158, protocol#282): in `mediaTypes` the `render` of each is
  `image` and its `anchoring` `spatial`, where both were `none`.
- Audio and video can be annotated, at a span of their time (Protocol 869db68,
  protocol#284): in `mediaTypes` the `render` of each of their types is `audio`
  or `video` and its `anchoring` `media-fragment`, where both were `none`.
- **Breaking:** the `render` of a row of `mediaTypes` is a `RenderMode`, `.text`,
  `.image`, `.pdf`, `.audio`, `.video` or `.none`, and its `anchoring` an
  `AnchoringModel`, `.textSelector`, `.spatial`, `.mediaFragment` or `.none`.
  Each was a `String`, and a comparison with one, such as `"image"`, no longer
  compiles.
- **Breaking:** Protocol 869db68 (protocol#305): a `.m4a` file is `audio/mp4`,
  which `SupportedMediaType` gains as `audioMp4`. A `switch` that names every
  case names it too.
- **Breaking:** Protocol 9c22d47 (protocol#285): an archive and an unarchive
  name no file. `MarkArchiveCommand` has no `storageUri` and no `keepFile`, and
  `MarkUnarchiveCommand` has no `storageUri`. `mark.archive` and
  `mark.unarchive` never sent one. The service text
  `archivistMessagesRefusalsUnarchiveWithoutFile` is gone with them.
- Protocol 9c22d47 (protocol#287): the Archivist refuses a file in a hidden
  place, one whose path has a part that begins with a `.` and is not `.` alone.
  `yield.resource` and `yield.createFromToken` fail for such a place, and a
  generation that names one fails once its content is made. The service texts
  gain the words of the refusal, `archivistMessagesRefusalsStorageUriHidden`.
- Protocol f801b06 (protocol#291): a gateway gives a caller that asks for one a
  range of a resource's bytes. The SDK reads them whole, as before.
  `GatewayRequestHeader` names its headers `range` and `ifRange`,
  `GatewayResponseHeader` `acceptRanges`, `contentLength` and `contentRange`,
  and `archivistMessagesHttpContentRangeNotSatisfiable` gives the words of the
  refusal.
- **Breaking:** who made something is never sent (protocol#279): the knowledge
  base names the maker, a person or software alike, from the account that made
  the call. `OfSpan` and `OfResource`, which `annotationOfSpan` and
  `annotationOfResource` build from, have no `generator`, nor do
  `PutBinaryRequest` and `YieldCreateCommand`. An annotation that states a
  `creator`, a `generator`, a `wasAttributedTo` or an `instrument` of its own is
  refused. What a generator's `provider`, `model` and `parameters` said, an
  `Instrument` says in its `provider`, `name` and `settings`.
- **Breaking:** an agent is who it is, and nothing else (protocol#279).
  `AgentSoftware` has no `provider`, `model` or `parameters`, and `AgentPerson`
  no `nickname`, `email`, `emailSha1` or `homepage`; neither has a `rest`.
  `AgentOrganization` is gone. An agent's `id` is required. The `generator` of
  an `Annotation`, a `ResourceDescriptor` and a `ResourceCreatedPayload` is one
  agent, never a list, and a `ResourceClonedPayload` has one; both payloads
  always state `generator`, `creator` and `wasAttributedTo`. This SDK refuses an
  agent that has any other member, as a log written by an earlier release may
  hold.
- **Breaking:** an agent does not say what it is called (protocol#289): its
  issuer does, in the `name` claim of its token, by which readers name it, as
  they name a person. Nobody may emit `principal:profile`, `session:joined` or
  `session:left`: the gateway refuses an emit of one. A worker's account needs
  no role.
- **Breaking:** a type of your own that conforms to `FrameNamespaceProtocol`,
  `MarkNamespaceProtocol`, `BindNamespaceProtocol`, `HeldJob`, `HeldMarkJob` or
  `HeldYieldJob` must take the `instrument` too.
- Of the service texts' refusals,
  `archivistMessagesRefusalsAnnotationWithProvenance` takes the place of
  `archivistMessagesRefusalsAnnotationWithCreator`,
  `archivistMessagesRefusalsExecutorNotSoftware`,
  `archivistMessagesRefusalsGeneratorNotExecutor`,
  `archivistMessagesRefusalsMultiAgentAnnotation` and
  `archivistMessagesRefusalsMultiAgentCreate`.
- **Breaking:** Protocol 31b32cb (protocol#298): whoever makes a clone says
  where its file goes. `CreateFromTokenOptions` requires a `storageUri`, after
  `content`, and `yield.createFromToken` sends it as it is given. The SDK made
  the place from the clone's title, at the root of the working tree, so two
  clones with one title shared a file, and a title with no letter a to z and no
  digit failed. `storageURI`, which made it, is gone. `storageFileName` still
  makes a file name from a title, for a program that proposes a place.
- **Breaking:** the calls that add to a vocabulary say whether they changed it
  (protocol#296); they gave nothing. `frame.addEntityType` gives `true` for a
  type the knowledge base did not have, and `frame.addTagSchema` for a schema
  that is new or differs from the one under its id; each gives `false` where
  there was nothing to change. `frame.addEntityTypes` gives the types that were
  new, in the order they were given. The protocol `FrameNamespaceProtocol` says
  so too, for a type of a caller's own that conforms to it. An Archivist that
  does not say is refused.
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
  `GetReferencedByResponseReferencedByItem`, or a `ConversationReference`. Each
  says which it is by its `kind`, and a reply whose references have none is
  refused.
- **Breaking:** a type of your own that conforms to `ContentTransport` must have
  `putMessage(conversation:turn:request:)`, `putGivenText`, `getConversation`
  and `getConversationRun(conversation:run:)`, and one that conforms to
  `BrowseNamespaceProtocol`, `MarkNamespaceProtocol` or `YieldNamespaceProtocol`
  the methods above. A `switch` that names every case of `ChannelName`,
  `UnscopedChannelName` or `OperationName` must name the new ones
  (protocol#303).
- An upload carries an `Idempotency-Key` where its route takes one. A message's
  path names its turn, so it carries none and is sent again as any other; a text
  a model is given carries none, and the client does not send it again but with
  a renewed credential (protocol#303).
- Of the functions of the service texts, `archivistLayoutStreamsResourcePath`
  takes the place of `archivistLayoutEventStreamPath`,
  `archivistMessagesHttpResourceEventsBadRequest` that of
  `archivistMessagesHttpEventsBadRequest`, and
  `archivistMessagesHttpResourceEventsReadFailed` that of
  `archivistMessagesHttpEventReadFailed`.
- Protocol 922c28a (protocol#304): a new resource replaces no file.
  `yield.resource` and `yield.createFromToken` fail as `conflict` for a place
  where a file of other bytes is, or where a resource has one, though it be
  archived or its file gone, and a generation that names such a place fails
  once its content is made. The Archivist replaced the file that was there. The
  service texts gain the words of the refusals,
  `archivistMessagesRefusalsStorageUriTaken`,
  `archivistMessagesHttpUploadPlaceEmpty` and
  `archivistMessagesHttpRepresentationPlaceEmpty`.
- **Breaking:** an address that opens one file takes the place of the media
  token (protocol#314). `auth.mediaUrl(resourceId:checksum:)` takes the place of
  `auth.mediaToken` and gives a `MediaUrl`. Its `url`, under the gateway's base
  URL, opens the one file of the resource that has the `checksum`, for what is
  given an address and nothing else, such as a media player or a download link.
  It does so for as long as its `expiresInSeconds` says, counted from when it
  was asked for, and each call asks the gateway for a new one. The token opened
  every file of a resource, and a program made the address of it itself. A
  gateway of the same Protocol is needed.
- **Breaking:** `GatewayOperations`, and `HttpTransport` with it, has
  `getMediaUrl(_:checksum:)` in place of `getMediaToken(_:)`, and
  `AuthNamespaceProtocol` has `mediaUrl(resourceId:checksum:)`: a type of your
  own that conforms to one must have them too. The initializer of
  `MediaTokenRequest` takes a `checksum`, and that of `MediaTokenResponse` an
  `expiresInSeconds` (protocol#314).
- The sdk conformance driver takes `media-url`, a `resource` and a `checksum`,
  in place of `media-token`, for Protocol's `sdk/wire/media-url`.
  `ConformanceStepBackendBackend` gains `addressOpened` (protocol#314).
- `mark.delegate` and `yield.delegate` are told how their job goes, by
  `job:announce`, and ask for its status on no timer (protocol#309). They ask
  only where they may have missed something: the stream opened again after a
  drop, an announcement was refused, or the queue let go of the job. An ask that
  failed and may yet be answered is made again after `jobAskAgainMs`.
- **Breaking:** a delegation whose job failed or was cancelled fails with a
  `DelegatedJobError`, whose `jobId` is a `JobId`, where it was a `JobError`
  whose `jobId` a generation that stalled could leave nil (protocol#309 and
  protocol#328).
- **Breaking:** the `jobStatusPollMs` of `ClientTiming` is `jobAskAgainMs`, and
  how long a `JobsStateUnit` waits to list again after a failure that may pass,
  as before (protocol#309).
- **Breaking:** `channelFacts` takes the place of `channelSchemas`, which gave a
  channel's `validate`; of `persistedEventPayloads`, which gave the `payload` of
  an event of the record's `ChannelShape.storedEvent`; and of the `stamps` of a
  `Channel` and a `ScopedChannel`, which have a `name` alone.
- **Breaking:** `browse.resourceAnchoredText` reads the text from the resource's
  files, and never waits (protocol#307). It is one request, for the resource with
  `Accept: application/vnd.xynolog.anchored-text+json`, and the knowledge base
  chooses the text that was read from the display's present bytes (protocol#339).
  An answer is never `unknown`: a resource nobody has is a request that fails.
- `browse.resourceGraph` asks for the resource with `Accept: application/ld+json`
  (protocol#339). What it gives is the same.
- **Breaking:** a `yield` job yields a resource or an anchored text
  (protocol#308). A `HeldYieldJob`'s `description` and the `params` of a
  `YieldJobDescription` are each a `YieldJobParams`, which is a
  `GenerationJobParams` or an `AnchoredTextJobParams`, and a `yield` job's
  result may be an `AnchoredTextJobDone`.
- **Breaking:** a `YieldJobFilter` has `params`, which say what the jobs it
  admits yield and, of a text, from which media type (protocol#308).
- **Breaking:** the `engine` of a `WorkerEngineHealth` may be nil: a worker's
  engine that reads files for their text has no model. A `WorkerEngineConfig` is
  one of the two (protocol#308).
- **Breaking:** an `ExtractionMethod` may be `.transcribed`, a text somebody
  wrote out, and is no longer `.textPassthrough` (protocol#307). The anchored
  text's own type, `application/vnd.xynolog.anchored-text+json`, is a
  `SupportedMediaType`.
- `bridgedChannels` and `resourceScopedChannels` name the channels they did, in
  the order of the bus registry's event map.
- **Breaking:** a client learns of what was added to a resource just as it
  opened it (protocol#333). The gateway says where a resource's scope begins
  on the first stream that carries it, in a `bus:resume-gap` for a new reason,
  `noLastEventId`. The client asks once more for what it holds of the
  resource, and resumes from there afterwards. It learns the same way of what
  was recorded while its stream was down, or while nobody observed the
  resource, where nothing had come on the scope before. That gap carries no
  `lastEventId`, so `lastSeenId` of a `BusResumeGap` is a `String?`.
  `metadata`, a `BusResumeGapMetadata?`, is new, and its `sequenceNumber` is
  the last event the gap stands for.
- **Breaking:** `ControlErrorCode` has `controlUnknownWorker` and
  `controlWorkerNameTaken`, so a `switch` that names every case of it names
  those too (protocol#295).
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
  `languageNotTaken`. An SDK of 0.8.4 or earlier refuses a reply that says so.

### Removed

- **Breaking:** `job.pollUntilComplete`, `JobPollOptions`, `Timings.jobPollMs`,
  `Timings.jobPollTimeoutMs` and the `jobSilenceMs` of `ClientTiming`
  (protocol#309). `mark.delegate` and `yield.delegate` give a job's end when it
  comes, and a `JobsStateUnit` each change of every job.
- **Breaking:** what a worker said of a job for whoever followed it to put
  together (protocol#328): `job.queued`, `job.progress`, `job.complete` and
  `job.fail`, the streams of them, with `JobEvent`, `JobCompleteCommand` and
  `JobFailCommand`; `job.stalled`, of `JobErrorCode`; the stall deadline of a
  generation, with `Timings.generationStallFloorMs`,
  `Timings.generationStallPerTokenMs` and
  `Timings.generationStallAssumedTokensCount`; and
  `willRetryAfter(retryCount:maxRetries:failureClass:)`, for the dispatcher
  alone decides whether a job is tried again. `job.announce` gives each job as
  it stands.
- **Breaking:** `Claims.health(of:)` (protocol#328): a `Worker` states its engine
  and what it accepts, and `claims.vitals` says the rest.
- **Breaking:** `parseDiscoveryDocument`, `textDiscovery`, `httpDiscovery`,
  `subscribeDiscovery`, `DiscoveryTransport` and `discoveryInterval`
  (protocol#317). They read the document a launcher wrote of the knowledge
  bases it manages, for Xynolog's web app, and both are gone. The document's
  types leave with them: `DiscoveryDocument`, `DiscoveryState`,
  `DiscoveryRead`, `DiscoveryManaged`, `DiscoveryAbsent`,
  `DiscoveryAbsentReason`, `DiscoveryUnchanged` and `DiscoveryDiff`; and so do
  `ClientDiscoveryAbsent`, the table of those reasons, `discoveryUrlPath` and
  `Timings.discoveryIntervalMs`. What a launcher manages is its control API's
  to say, in a `KnowledgeBaseStatus`.
- **Breaking:** the service role `browser` (protocol#317):
  `ServiceRole.browser` and `SettingsPathParamsDocument.browser`, and its stack
  document's types, `Browser` and `BrowserSpec`. A launcher released before
  this still names the role in its status, so a program that reads one moves
  with its launcher.
- **Breaking:** the path `/resources/{id}/jsonld`, and the `Link` header that
  named it (protocol#339): `GatewayRoute.getResourceJsonLd`,
  `GatewayMedia.getResourceJsonLdAnswers` and `GatewayResponseHeader.link`. A
  resource's own address gives its description to who asks for
  `application/ld+json`, by `GatewayRoute.getResourceRepresentationAsLdJson`,
  whose type is `GatewayMedia.getResourceRepresentationAsLdJsonAnswers`.
  `ArchivistRoute.getResourceJsonLd` goes too: the Archivist gives the
  description by `ArchivistRoute.getResourceContent`, asked the same way. And
  `archivistMessagesHttpJsonldNotFound()` goes, whose place
  `archivistMessagesHttpContentNoResource(id:)` takes.
- **Breaking:** the separate store of anchored texts (protocol#307): the
  gateway's route that read it, and the Archivist's five; `AnchoredTextEntry` and the other types of an entry, its
  stamp and its write; the reason `unknown` for a text's absence;
  `Timings.anchoredTextReaskMs` and `Timings.generatedTextAsksCount`; the
  channels `smelt:rebuild-anchors`, `-ok` and `-failed`; `pdfsAtOnce` and
  `anchoredTextDir` of the services' settings; the functions for what is gone;
  and the span `content.get_anchored_text`.

### Fixed

- An upload whose `format` holds a carriage return and a line feed together is
  refused, as one with either alone was. Before, what followed them was sent as
  a header of the file's part.
- A request whose reply comes before the gateway has answered its emit no longer
  cuts the emit off, which closed its connection. The request settles at once,
  as before; the attempt its emit is making goes on to its end, and no other is
  made. One that fails is told on the error stream, as any emit's failure is.
  Emits go one at a time, so the next waits for it, for `Timings.emitTimeoutMs`
  at most. A request that times out or is abandoned, and a transport that is
  disposed, still give up an emit in flight.
- No number in the `viewrect` of an annotation that `annotationOfSpan` builds is
  written with an exponent, which no reader takes. A very small one was written
  as `5e-05`, and the annotation was then shown nowhere.

## 0.8.4

### Added

- `ProtocolData`: Protocol's printed tree, read into this module's types
  from the root a test names. Each of Protocol's tables has a loader that
  reads it as the models' type of its schema where the SDK has one, else as
  a type `ProtocolData` declares from the table's model, each oneOf an enum
  with a case for each member, told apart as Protocol's decoder tells them.
  `schema(root, id)` reads a schema by its `$id`; `openapi`,
  `archivistOpenapi`, `sdkSuite` and `workerSuite` read the OpenAPI
  documents and the conformance corpus's suites as their JSON; `tables` and
  `schemaIds` list what it has. A file missing from the tree, or one that
  does not read as its type, throws `ProtocolDataFault`. This package's
  tests read Protocol through it alone, and a product's tests can too.
- Each error the SDK throws is a `LocalizedError`, so Foundation's
  `localizedDescription` says the error's own sentence rather than "The
  operation couldn't be completed": `TransportError`, `BusRequestError`,
  `SignInError`, `SessionError`, `JobError`, `IdentityUnverifiableError` and
  `UnknownKbError` say their `description`, `SpanRefusedError` its `message`,
  `InvalidIdentifier` the value, the kind and the pattern it does not match,
  as the TypeScript and Python SDKs do, and `MultipleConsumers` that an event
  sequence has one listener.
- `deriveViews(_:resource:annotation:)` reads the flat views of a knowledge
  graph's main resource as the generated `KnowledgeGraphViews`: its
  `connections` (each edge out of it that is no citation), `citedBy` and
  `citedByCount` (the resources whose annotations cite it, once each), and
  `siblingEntityTypes` (the entity types of the other annotations on it),
  each in Protocol's stated order. Each connection's and citer's
  `resourceId` is a `ResourceId`, so it throws `InvalidIdentifier` on a citer
  or a connection's target that is no resource's id. Protocol's
  `librarian/derive-views-cases.json` runs in the unit suite.
- `SignInStoreNames`: the type of Protocol's `sign-in-store/names.json`
  table, by the table's own schema, with a type for each of its entries.
- `signInFileName`: the name of the launcher's store in `stateDir`, generated
  from that table, as `signInLockName` is, so a caller gives
  `SignInStore(path:)` the launcher's path without spelling its name.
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
  kind of id. `kbDid(_:)` returns a `KbDid`, the type `LibrarianHealth`,
  `SmelterHealth` and `WeaverHealth` take for `kb`, where it returned a `UserId`.
  `KbDid` is an `Identifier`, whose initializer throws `InvalidIdentifier` for
  text that is not `did:web:` and a domain, where it took any text.
  `ConnectionIdentity.did` is a `KbDid`. Protocol d4dc079 (protocol#198) types
  the rest the same way. `NewKnowledgeBase.did`, `KnowledgeBase.did`,
  `Expected.did`, `KbReadVerdictConflict.observedDid`, and
  `KbIdentityConflict.expectedDid` and `observedDid` are `KbDid`, where they were
  `String`. So are `expectedDid` in `BeginAuthorizationOptions`, `SignedIn` and
  `PendingAuthorization`, `DiscoveredKB.did`, and the `did` of `CodespaceRoot`,
  `LocalRoot` and `KnowledgeBaseStatus`.
- **Breaking:** a received or stored JSON text holding a string with a raw
  character below U+0020, in a value or a member's name, is no JSON wherever
  it holds it (F483): `readJSON` refuses it with a `DecodingError` that names
  the way to the string, before JSONDecoder reads the text. A read to a
  generated type now refuses one in a member the type never reads
  (`{"message":"m","extra":"a\u0001b"}` with the U+0001 raw), which it read
  before, since JSONDecoder checks a string only when it decodes it: a
  response's body is a `TransportError` (`answered invalid`), the gateway's
  `ProtectedResourceMetadata` and the issuer's user answer a `SignInError`,
  and a stored sign-in (`storedSession`) none. A kept cache's document, the
  sign-in store's file, a token's claims, an issuer's token answer, a
  discovery document and a stream's line, each read as a whole, already
  refused one, as a `typeMismatch` that named no raw character; now each
  refuses it by the same check. A raw U+007F and an escaped `\u0001` are read
  as before. A number past the greatest double (F478) was already no JSON
  wherever the SDK reads JSON, and still is.
- **Breaking:** an annotation's id refuses a body holding a whole number
  past 2^53 (9007199254740992) in magnitude, which a double holds too
  (`9007199254740994`, 2^63, `1e21`): the derivation throws, and no id is
  derived, as for a number that is not whole. Before, it wrote the number as
  Foundation's `%.0f` writes it, which on Linux writes 2^63 as
  `9223372036854776000`.
  One from -2^53 to 2^53 is its digits as before, however it is written. A
  `JSONValue` holds a number as a `Double`, so a body given as values holds
  no whole number a double does not hold. The builders' bodies hold no
  number, so no builder meets the refusal, and no signature changes.
  `ProtocolData.AnnotationsIdCasesCasesItem`, a case of Protocol's
  `annotations/id-cases.json`, is an enum: `.derived`, a case with its `id`,
  or `.refused`, one whose body is refused. Its runner reads each body with
  each whole number at the value its text states, and refuses one whose
  double is not that number (`9007199254740993`, `9.007199254740993e15`).
- A request made in no trace is sent in none when nothing records its span:
  with no tracer installed, or with one whose sampler drops the span, an
  emit, a content read and an upload carry no `traceparent` to the gateway,
  and the bus log writes them with no `trace=`. OpenTelemetry's noop tracer
  gives a span begun with no parent fresh random ids, which the SDK sent as
  the request's trace, so the gateway put the reply to an emit in a trace no
  tracer began and the reply was delivered in it, where Protocol's
  `Delivered.trace` says it is delivered in none. A request made in a trace,
  carried or recorded, is sent in it as before.
- The clock cases' unreachable gateway fails each connection as its request
  arrives, not as it is accepted. A close that reached AsyncHTTPClient before
  its pool had set the connection up was taken for a connection never made,
  and the pool made it again for the same request
  (`retryConnectionEstablishment`), so the gateway counted an agent's one try
  as two and `unreachableAgentSignIn` never settled: 5 runs in 2,000 under
  load, none in 4,000 now.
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
  `ProtocolData.BusRegistryTable` gains `mayEmit`,
  `ProtocolData.annotationsRegionCases` reads the new table, and the service
  texts gain `gatewayMessagesMessagesNotEmitted` and
  `gatewayMessagesMessagesEmitForbidden`. The SDK reads no selector's
  region, so it runs none of the table's cases. What the SDK sends does not
  change.
- Protocol 88fd682 (protocol#221): an account has one token in a process.
  `AgentToken` renews its token, on its schedule and when the gateway
  refuses it, by naming the one it holds to its `ServiceToken`, which grants
  another only while that token is the one it holds, and otherwise gives the
  one held, once any grant under way has ended; the agent had a grant made
  each time. So one grant serves the agent and any other user of its
  `ServiceToken`: an agent and a client asking that `ServiceToken` for
  `authorization()` sign in on one grant, and a token that falls due is
  renewed for both by one, as Protocol's clock cases `sharedAccountToken`
  and `refusedAccountToken`, which `ClockCasesTests` runs, hold. No
  signature changes.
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
  made of. `librarianMessages`, a `LibrarianMessages`, holds the words of the
  Librarian's refusals to start. `inferenceProviderKeys`, an
  `InferenceProviderKeys`, says of each provider, by its name, whether it
  takes a key (`always`, `where-set` or `never`) and what it is called, each
  an `InferenceProviderKeysProvidersValue` whose `key` is an
  `InferenceProviderKeysProvidersValueKey` and whose `called` is a text.
  `ProtocolData.librarianMessages` and `ProtocolData.inferenceProviderKeys`
  read the two tables from Protocol's tree. The service texts gain a function
  for each new text: the factory's, such as
  `workerMessagesFactoryKeyRequired(called:)`; the Librarian's own refusals to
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
  `weaverMessages`, a `WeaverMessages`, holds the Weaver's, and
  `ProtocolData.weaverMessages` reads it from Protocol's tree. The service
  texts gain a function for each placeholder of a logged field,
  `weaverMessagesLogged*`, such as
  `weaverMessagesLoggedRebuildMalformedFieldsError(fault:)`. `Fault.said` is
  generated from Protocol's new `client/fault-words.json`, word for word what
  it was. The SDK types no table of them.
- **Breaking:** Protocol 10e0798 (protocol#234): what refers to a resource is a
  page. `gather.referencedBy` takes `filters`, a `ReferencedByFilters` of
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
  `yield` job to PDF are rows. The service texts gain a function for each new
  text: its three errors, such as `workerMessagesErrorsPdfUncompiled(said:)`,
  what is said of a compile that was ended, and the fields of its logged rows. `Timings.pdfCompileTimeoutMs`
  is how long one run of the `typst` program may go on. The worker's prompt
  cases hold a prompt that asks again for a PDF whose source did not compile,
  with what it hands back (`WorkerPromptCasesRepair`). The `count` element of
  `worker/answer-formats.json` states no `minimum` and no `maximum`. The doc
  comments of the worker's messages say more, as Protocol does.
- Protocol 31a720e (protocol#243): the messages a Librarian logs that a reader
  of its output relies on are rows. `LibrarianMessages` gains `logged`, and the
  service texts a function for each text a row fills, such as
  `librarianMessagesLoggedTextScoresFieldsResources(resources:)`.
- **Breaking:** Protocol 31a720e (protocol#236, protocol#242): a service
  refuses a configuration document that is not its schema's in one line.
  `serviceEnvironmentBootRefusalsRefusalsInvalid` of the service texts writes
  that line, and its last parameter is `fault`, where it was `members`: the
  `said` of the document's first fault, in place of a line for each way the
  document is not its schema's. The functions that wrote those lines are gone:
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
  its output relies on are rows, and the service texts gain a function for each
  text a row fills, such as `workerMessagesLoggedClaimDeclinedFieldsDomain`.
  `Timings.inferenceTimeoutMs` is how long a worker gives one generation, and
  `Timings.inferenceHeartbeatMs` how often it says again where a detection
  stands while it awaits one.
- **Breaking:** Protocol ce5d8f8 (protocol#245): what every inference
  provider's driver says is one set of rows, where Ollama's and Anthropic's had
  rows of their own. Of the service texts, `workerMessagesErrorsRefused` is the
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
  metric's values are in. `Timings.inferenceLimitsTimeoutMs` is how long a
  service asked for its engines' limits waits for what a provider says of one.
- Protocol 77a4fb7 (protocol#249): a job that fails on a 409, a conflict with
  what something else holds just then, is tried again. `RetryContext.job` is
  the rule that says so, and it answers that the status is worth another
  attempt, where it answered that it was not.
- **Breaking:** Protocol cf5c3f7 (protocol#256): a Librarian's health says more
  than that it is up. `LibrarianHealth` requires `stream`, `stores` and
  `models`: the state of its stream of the bus, and how the last thing it asked
  of each store and of each model ended, as `LibrarianStoreAsked` and
  `LibrarianModelAsked`.
- Protocol cf5c3f7 (protocol#256): `librarianMessagesBootSchemaUnheld` is a
  Librarian's refusal to start with a model that holds no reply to a schema.
  `Timings.inferenceSchemaTimeoutMs` is how long one that starts waits to learn
  whether its models hold a reply to a schema. `librarianPlaces` is
  `librarian/places.json`, how many requests of a channel it answers at once
  and how many wait, and `librarianMessagesFailuresBusy` is what it says to one
  more. The other messages it logs of its own have a function for each text
  they fill.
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
  `ProtocolData.InferenceDriverCasesModelsValue` gains `maxInputTokens`, the
  most input a case's model reads, where the case states it.

### Fixed

- Text of any length is held to its schema's pattern. Where a pattern repeats a
  group, as base64's does, a function called itself once for each repetition,
  so a long text could exhaust the stack.
- A held job sends every message in its own trace as C# does
  (WORKER-CONTRACT T1): its lifecycle messages, `mark:commit` and the
  `browse:annotation-requested` question an unacknowledged commit asks. A
  span active where one is sent is kept when it is of the job's trace, so a
  worker's own span for the job is the parent of the `bus.emit` span. Before,
  each was sent as a child of the job's carrier, and a worker's spans for the
  job held none of them. Code in another trace, or in none, still sends in
  the job's trace.
- `mediaTypeForExtension` gives an alias the media type of the extension it
  spells, as the TypeScript and Go SDKs do: `jpeg` is `image/jpeg`, `htm`
  `text/html`, `markdown` `text/markdown` and `yml` `application/yaml`.
  Before, it gave the extension the alias spells (`.jpg`, `.html`, `.md`,
  `.yaml`), which is no media type.

## 0.8.3

### Added

- `SchemaTexts`: the texts a service or the launcher validates against, each
  JSON as Protocol states it. `gatewayOpenAPI` and `archivistOpenAPI` are the
  two OpenAPI documents, bundled whole, as the gateway serves its own.
  `serviceSchemas` is the component schemas and the services' own, as JSON
  Schema draft 7. `controlSchemas` is every schema a control message is read
  against, and every schema those refer to, by its `$id`. `stackSchemas` is
  the same for a stack document, and `stackKindSchemas` gives the `$id` of
  each kind's schema, with the project file's by its title.
- `ControlMethod.paramsSchema` and `resultSchema`, and
  `ControlNotification.paramsSchema`: the `$id` of each schema a message is
  read against. `Control.errorDataSchema` is the error data's.
- `ArchivistRoute.connectSeconds` and `readSeconds`: how long a caller waits
  for the Archivist, its document's `x-xynolog-limits`.
- `McpTool.tools`: every tool `xynolog mcp` serves, in the order `tools/list`
  gives them. Each `McpTool` states its name, title and description, the
  client surface methods it calls, its `readOnlyHint` and `destructiveHint`,
  and its input schema and output schema (`nil` where it answers in text
  alone), each JSON text whose references name its own `$defs`. The list is
  a static of `McpTool`, as `McpTools` is Protocol's table type.
- `McpTools` and its parts, the type of Protocol's `mcp/tools.json`.
- `channelSchemas`: each channel, by its name, and the component schema the
  gateway validates a payload emitted on it against, `nil` where it validates
  none, for every channel of Protocol's `bus/registry.json`.

## 0.8.2

### Added

- `codeVocabularies`, each vocabulary of Protocol's `errors/codes.json` by the
  name a schema's `x-xynolog-codes` names it by, with its codes in its order: a
  text such a schema states is a code of the vocabularies it names when it is
  one of their codes. The shape cases' `x-xynolog-codes` rows hold each code to
  it.
- `controlServiceGroups`, Protocol's `control/service-groups.json`: the group
  each service role is in, as `xynolog status` shows them together and
  `--group` starts and stops them, each group's roles in the order status reads
  them.
- `Bus.answer(_:_:handle:)`, Protocol's `wire.answer` (bus/answer-cases.json):
  answers one request of an operation, as a typed read of its request channel
  gave it, under its correlation id. A delivered request is handed to the
  async throwing `handle` in its trace, and what it answers with is sent on
  the result channel. A `CommandError`, now an `Error`, that it throws is sent
  on the failure channel as it is, and any other error as a `CommandError`
  whose `message` is the error as `String(describing:)` writes it. A failure
  states again each of the operation's `failureNames` as the request states
  it. A refusal is never handed to `handle`: it is answered on the failure
  channel with its first fault, when it carries a correlation id and its
  payload states what the failure names as the failure allows it, and is not
  answered otherwise. It throws what the send throws. The task's own
  cancellation is no failure: a `CancellationError` that `handle` throws while
  the task is cancelled is thrown again and nothing is sent, and one it throws
  while the task is not is answered as any other error is.
- Protocol 0900589 (protocol#158): the services' followed and applied channels
  are tables, `librarianFollowed`, `smelterApplied` and `weaverFolded`, and
  the messages more than one service logs are `serviceTelemetryMessages`. A
  confirmed knowledge base is logged from that shared row, so
  `serviceTelemetryMessagesLoggedConfirmedFieldsDomain` and its `did` beside
  it take the place of `workerMessagesLoggedConfirmedFieldsDomain` and its
  `did`. The logger's simple line states its {message}, so
  `serviceTelemetryLogLinesLoggerSimple` fills it.
- A function for each text of the services' tables that is filled, beside
  the tables. Each of the text's placeholders is a labelled parameter, in the
  order they appear: `archivistMessagesRefusalsUnassignedJob(channel:jobId:
  resourceId:)`. An event file's number is a `UInt`, written in the table's
  `digits`.
- The Librarian's answer formats (protocol#157), `librarianAnswerFormats`, a
  `LibrarianAnswerFormats`, with the other tables the services keep to: the
  schema of one element a prompt asks a model for, by the prompt's name
  (`score`, `reference-suggestions`), as it is sent: the schema's body,
  without its `$schema` and `$id`.
- `heard(_:_:)`, Protocol's `bus.heard` (protocol#156), for a `Channel` and
  a `ScopedChannel`: what a typed read of the channel gives for one thing
  its transport carried. A program that reads several channels as one
  stream, in the order they were delivered, reads each frame as its
  channel's with it. What names another channel throws `TransportError`
  (`.error`).
- A held job gives its params as the worker read them, typed by its verb and
  without what the dispatcher adds: `HeldMarkJob.description` is a
  `MarkJobParams`, `HeldYieldJob.description` a `GenerationJobParams`
  (WORKER-CONTRACT R3, protocol#148). Read them there rather than decoding
  `record.params` again. A type of your own that conforms to either protocol
  gives it.
- `ClientTiming.timingRows`, `TransportTiming.timingRows` and
  `ClaimOptions.timingRows`: each member, by the name of its entry of
  Protocol's `client/timing.json`, as a key path, generated from the table.
- `persistedEventPayloads`: each event of the record, by its type, and the
  component schema of the payload it carries, generated from the bus
  registry, as the other SDKs offer a recorded event's payload by its
  channel.
- `ByteStream`, Protocol's bytes read once as they arrive: `Events<Data>`.
- `JobEventKind`, Protocol's kinds of a delegation's event.
- The testing kit's `SharedStorage.settled()` waits until each of a
  context's subscribers has handled every change it heard from another.
- `OptionDefaults`, what an option the client decides is when its caller
  leaves it out, generated from Protocol's `client/option-defaults.json`.
- A type for ten of Protocol's tables that no service keeps, each typed by
  the table's own schema: `ClientDiscoveryAbsent`, `ClientRefresh`,
  `ClientTesting`, `ControlCli`, `ErrorsCodes`, `IdentifiersKinds`,
  `MediaTypesRegistry`, `SdkTelemetryTelemetry`, `SessionOauth` and
  `SignInStoreOwnerOnly`.
- `ServiceEnvironmentVariable`: every environment variable a Xynolog service
  reads, beside its configuration document, by its name
  (`ServiceEnvironmentVariable.xynologBusLog`). The bus log reads its variable
  by it.
- A type for every schema Protocol states, not only the gateway's components:
  the Control API's methods, notifications and errors (`AboutParams`,
  `ErrorData`, `RequestId`, …), the stack's kinds (`Inference`, `Issuer`,
  `KnowledgeIndex`, `Runner`, …), `ProjectConfig`, `FollowerFollowing`, the
  conformance documents, and the rest.
- The Control API's table, `Control`: each method as a `ControlMethod` typed by
  its params and result, with whether it is exclusive and the notifications
  it sends, and each notification as a `ControlNotification` typed by its
  params, with the `ControlSender` that sends it.
- Protocol's tables are public: an `Operation`'s `request`, `result`,
  `failure` and `replyNames`; a channel's `stamps`; `Timings` and
  `RetryBudget`; `resourceScopedChannels`; `telemetrySpans`,
  `telemetryMetrics` and the telemetry attribute keys; `oauthClients`,
  `signInScope`, `ownerOnlyDirectory`, `ownerOnlyFile` and `signInLockName`;
  `mediaTypes`, `extensionAliases` and `encodings`; `locales`, the languages
  Xynolog supports; `cacheQueries`;
  `credentialNames`; `traceField` and `userField`; and the gateway's
  `GatewayRoute`, `GatewayMedia`, `GatewayHeader`, `UploadField` and
  `clientSecretForm`.
- The tables the services keep to, each as its schema's model: the
  environment they read and why they refuse to start (`serviceEnvironmentVariables`,
  `serviceEnvironmentBootRefusals`), what they tell OpenTelemetry and log
  (`serviceTelemetryTelemetry`, `serviceTelemetryLogLines`), each service's
  messages, the jobs' budgets and storage, the worker's answer formats, the
  gateway's media token and response headers, the archivist's layout and
  default entity types, the embedding requests and the bounds of the bus's
  replies, and all of them by file as `serviceTables`.
- `ArchivistRoute`: each of the archivist's operations, its method and path.
- `retryRules`, `retry/rules.json` as its schema's model, and `RetryContext`,
  which says by those rules whether a failure in a boot, a transport, a
  refresh, a job or a follower's ask for its job's status is worth another
  try.
- `faultOf(_:_:)` and `Fault`: the first fault a value has as a schema Protocol
  states, named by its member and its reason, and what every SDK says of it.
- `Claims.health(of:)`: what an engine claiming with these claims says of
  itself to a worker's health endpoint, as `WorkerEngineHealth`.
- What a value is held to before it is read takes in more of its schema: a
  pattern's groups and alternatives (`^(GET|POST) /`), a set of members an
  object may not carry together, the fewest members it carries, and what its
  members' names must be.
- `ControlRpcCode`, each code of `control/rpc-codes.json`, and
  `ControlErrorCode.rpc` and `retryable`: the JSON-RPC code each control error
  code is answered with, and whether a request it failed is worth sending
  again, generated from `control/rpc-codes.json` and `errors/codes.json`.
- `discoveryUrlPath`, where a launcher's discovery document is, generated from
  `client/surface.json`.
- `continuing(_:_:)` runs its body in a trace an application holds, a frame's
  `trace` or a held job's, so a span begun in it continues that trace, as Go's
  `Continuing` and Python's and Rust's `continuing` do. The trace is read as W3C
  trace context whatever propagator the process installed, or none. With no
  trace, or one W3C trace context does not read, the body runs in the context
  it was called in.
- `readJSON(_:from:)`, the SDK's one reader of a JSON text, as Python's
  `xynolog.model.json_value` is: a number whose text rounds to zero is that
  zero, whatever its exponent, and a text that holds a number past the
  greatest finite double is refused, as no JSON.

### Changed

- **Breaking:** Protocol 5c4b99d: a `Root` is one of two, told apart by its
  `placement`: a `LocalRoot`, a clone on this machine, which always states its
  path and whether it is present; or a `CodespaceRoot`, a codespace stack,
  which states its repository and codespace. Each holds only what its placement
  has, where one record held each member as optional.
- **Breaking:** a service is named by a `ServiceRole`, not a text:
  `LogRecord.service` and `LogsFollowResult.services` hold them.
- **Breaking:** the gateway's headers are two groups, those its operations are
  asked with (`GatewayRequestHeader`) and those they answer with
  (`GatewayResponseHeader`), in place of `GatewayHeader`. A `Binary` runs
  Protocol's `json/binary-cases.json`.
- **Breaking:** the SDK takes Protocol 539279b (protocol#164, protocol#166).
  `HttpTransport`'s stream refuses a frame whose payload holds a number that
  rounds past the greatest finite double to an infinity (`1e400`, `-1e400`,
  an integer of 400 digits), `malformed` at the member that holds it, where
  JSONDecoder refused the whole line and the failure report was told it was
  no frame. The member is named as any fault's is, an array adding no step
  (`payload.items.share`). A fault of the frame's own is found first, and of
  two such numbers the first the line holds. The refusal goes to the
  channel's readers as `Carried.refused` and `Heard.refused`, its
  `FrameRefusal` with no `payload`, as any refusal of a frame whose payload
  holds such a number, and a request awaiting the frame's correlation id
  fails at once. `1.7976931348623157e308` is delivered.
- A frame whose payload holds a number that rounds to zero (`1e-400`,
  `-1e-400`, `2e-324`) is delivered with that zero, `-0` for a negative one.
  JSONDecoder refused the whole line, and the failure report was told it was
  no frame.
- The SDK takes Protocol 716b8d1 (protocol#170). Every JSON text it reads is
  read as the stream reads a line: a gateway's or an issuer's response body,
  a stored session, knowledge base, cache or sign-in store, a discovery
  document and a token's claims. A number there that rounds to zero
  (`1e-400`, `-1e-400`, `1e-9223372036854775809`, `0e9223372036854775808`)
  is read as that zero, where JSONDecoder on Linux refused the whole text;
  one that rounds past the greatest finite double (`1e400`) is still read as
  no number, and the text that holds it as no JSON. Every integer
  Protocol states has a least value, so a typed read and the Required table
  refuse one below it: a count, size, index or delay below 0; an `attempt`,
  a page, a format version, a sequence number or a `limit` below 1; a
  `RequestId` below -(2^53 - 1). `ConformanceFailure.status` and
  `ConformanceStepWire.status` are `HttpStatus?`, where they were `Int?`.
- The conformance driver reads each harness line with `readJSON(_:from:)`,
  as the SDK reads a JSON text, and the SDK reads its Protocol tables so: a
  line holding `1e-400` is read with that zero, where JSONDecoder on Linux
  refused the line as invalid driver input.
- The Required table states a `Binary` text (`format: binary`) as the
  base64 of its bytes (RFC 4648 §4): padded to a whole four, and the bits a
  padded last four leaves unused zero. A value whose `Binary` member is any
  other text is refused by the table, alike in all nine SDKs; before, only
  the SDKs whose decoding reads base64 refused it.
- The SDK takes protocol#154 and protocol#155, with no change in what it
  writes or how a signal fails. A number an open extension carries was
  already held as a `Double` and written by the rule, and a test now holds
  every case of `json/number-cases.json` so; a signal whose payload holds a
  NaN already throws in the caller's call.
- **Breaking:** every `number` member the SDK sends the gateway is written as
  ECMA-262's Number::toString writes it, as RFC 8785 writes a number
  (protocol#153): a whole number below 10^21 in magnitude as its digits
  (`123456789012345680000`, where it was `1.2345678901234568e+20`), a number
  of at least 10^-6 in magnitude as a decimal (`0.00001`, where it was
  `1e-05`), any other with an exponent written with no leading zero (`1e-7`,
  where it was `1e-07`), and negative zero as `0`, where it was `-0`. An
  emit's payload, a subscription and the JSON fields of an upload are all
  written so.
- The conformance driver reads `OTEL_TRACES_SAMPLER` beside
  `OTEL_EXPORTER_OTLP_ENDPOINT`, as OpenTelemetry's Swift SDK does not: under
  `always_off` it drops every span and still exports its metrics; any other
  value stops it. The wire driver's `frame` line carries the trace the frame
  was delivered in, when it was delivered in one (protocol#151).
- A read of a resource's graph, annotations or anchored text writes a bus log
  line, as the other eight SDKs do: a GET on `content` naming the resource
  and the read (`"graph"`, `"annotations"` or `"anchoredText": true`), in the
  trace its request is sent with. A read as a stream names `"stream": true`.
- **Breaking:** a generated enum's case for a value all in capitals is that
  value as one word in lower case, as the other eight SDKs keep it whole:
  `GET` is `.get`, `POST` `.post`, `PUT` `.put`, `JWT` `.jwt`, `HS256`
  `.hs256`, and the bus log's ops `.emit`, `.recv`, `.sse`, `.put`, `.get` and
  `.linger`. They were split letter by letter (`.gET`, `.pOST`, `.jWT`,
  `.hS256`, `.eMIT`).
- **Breaking:** the SDK takes protocol#150, which states the bus log's ops as
  an enum. `ServiceTelemetryLogLinesBusOpsItem` is that enum, generated with
  the other Protocol types, and the log-lines table's `bus.ops` holds it,
  where it held strings. The bus log names an op by it, where it named it by
  its own `BusOp`.
- The bus log (`XYNOLOG_BUS_LOG`) writes to stderr, where it wrote to
  stdout, as every Xynolog SDK now does: a program's stdout is its own.
- A bus log line shows the trace what it says travels in, as Protocol's
  `service-telemetry/log-lines.json` states: an emit's, an upload's and a
  read's, the trace the traceparent it is sent with names, and none when it
  is sent with none; a frame's, the trace it is delivered in.
- A bus log line's payload writes `/` as it is, where it wrote `\/`, as
  the other eight SDKs write it.
- **Breaking:** the testing kit's `ScriptedTransport` delivers what is
  emitted through it, and each request before its reply, as a gateway relays
  a frame: to a stream that names its channel, or holds its scope, in the
  trace it was sent under, written as W3C trace context. It delivered neither.
  A request its schedule rejects is not delivered. A test whose client hears
  a channel it also emits on, such as `beckon:focus` over `bridgedChannels`,
  now hears its own frame, as the Python, Rust and Kotlin kits' tests do.
- **Breaking:** every request to the gateway, an emit among them, carries
  the `traceparent` and `tracestate` of the trace it is made in written as
  W3C trace context, whatever propagator the process installed, or none
  (EVENT-BUS § Trace context on a relayed frame), where it carried what the
  installed propagator wrote: nothing under one that writes no
  `traceparent`, such as B3's. Headers other propagators write, `baggage`
  among them, no longer travel to the gateway, which reads W3C trace
  context alone. The trace the bus hands a transport for an emit or a
  request, the caller's active span's, is written the same way. A carried
  trace was already read as W3C trace context.
- **Breaking:** a member that counts things is an `Int`, where it was a
  `Double` (protocol#144): `total` of `GetAnnotationsResponse`,
  `GetAnnotationHistoryResponse`, `GetEventsResponse` and
  `ListResourcesResponse`, that page's `offset` and `limit`, `maxTokens` of
  `GenerationJobParams` and `GenerationJobRequest`, and `InferenceLimits`'
  `contextTokens` and `maxOutputTokens`. A count is read only when it is a
  whole number within its bounds (a page's `limit` is at least 1), and is
  written as an integer.
- A held job is in the trace its claim's reply was received in, the
  `bus.recv:job:claimed` span (Protocol's `bus.recv:{channel}`): every message
  the job sends is sent in it, and the SDK begins no span of its own for the
  job. A reply is received in at most one such span, its transport's: one its
  transport delivers in no trace, as the HTTP transport and the testing kit's
  `ScriptedTransport` do when no tracer records its span, and a transport of
  your own may, gives the job a fresh trace begun through no tracer, its
  ids drawn from the system's secure random source, unsampled (`-00`). The
  SDK began a `job:<jobType>` span, which Protocol's telemetry table does not
  name, with a `job.id` attribute it does not name either.
- A frame the HTTP transport receives is received in a `bus.recv:{channel}`
  span, a child of the trace it was sent under, or, for one sent under none or
  under a trace the table refuses, the root of a trace of its own, never a
  child of whatever span was active (protocol#149). The trace it states
  (`ReceivedFrame.trace`, so `Delivered.trace`) is that span's when the
  installed tracer records it, sampled. When no tracer is installed, or the
  sampler drops the span, it states the trace it was sent under, or none for
  one sent under none: the SDK invents no trace for it, and the bus log's
  `RECV` line for it carries no `trace=`. A held job is the exception: one
  whose claim's reply came in no trace states a fresh one (WORKER-CONTRACT
  T1). A frame stated the trace it was sent under, or none, whatever the
  tracer, and its `RECV` line the id of a trace no tracer began.
- **Breaking:** the `"refused"` branch of a conformance step's `turnedAway` is
  a type of its one value, generated from Protocol's `ConformanceStep.json`,
  so no other text reads as it: `ConformanceStepBackendTurnedAway.refused`
  holds a `ConformanceStepBackendTurnedAwayRefused`, where `.text` held a
  `String`.
- A test counts at a gateway on a real socket what `whoAmI`, a session's ask
  of who its token is, and a read of the transport send when the connection
  the `HTTPClient` pooled is closed with no answer, and again on the next:
  each reaches the gateway twice, so the SDK's one resend is the only one and
  AsyncHTTPClient sends none beneath it (`TRANSPORT-CONTRACT.md` § Failures).
- **Breaking:** `HeldJob.trace` is a `TraceCarrier`, where it was a
  `TraceCarrier?`: a held job always has a trace (WORKER-CONTRACT T1), the
  trace its claim's reply was received in, a child of the one the reply was
  sent under or, when it was sent under none, a fresh one. The trace a job
  sends in is written as W3C's `traceparent` whatever propagator the process
  installed.
- A service account's client secret form posts the grant the generated
  `ClientSecretFormGrantType.clientCredentials` names, where it spelled
  `client_credentials` by hand.
- **Breaking:** the client's namespaces are protocols generated from
  Protocol's `client/surface.json`, `BrowseNamespaceProtocol`,
  `MarkNamespaceProtocol` and the rest: `XynologClient.browse` and its
  siblings are `any BrowseNamespaceProtocol` and so on, and the structs
  behind them (`BrowseNamespace`, …) are internal. A method's first parameter
  is unlabelled when it is the method's only required one, and every other is
  labelled; each protocol's extension gives its methods with the parameters a
  caller need not give left out. So:
  - `browse.files(dirPath:sort:)`, where it was `files(_:sort:)`; each is
    optional, the root and by name where it is nil.
  - `beckon.attention(_:annotationId:)`, where it was
    `attention(resourceId:annotationId:)`.
  - `match.requestSearch(input:correlationId:)`, where it was
    `requestSearch(_:correlationId:)`.
  - `yield.delegate(_:stallDeadlineMs:)`, where it was
    `delegate(params:stallDeadlineMs:)`.
  - `mark.delegate` and `browse.resourceViewed` throw, as every delegation
    and every signal does.
- **Breaking:** `XynologBrowser` follows what another context writes to its
  storage as protocol#140 states it (`session/registry-cases.json`,
  `writtenElsewhere`), save which knowledge base is active, which is each
  registry's own: another context's `activeKey` changes nothing it holds,
  where it activated the knowledge base written there. It holds the
  knowledge bases storage holds, and activates the first left, or none, when
  the active one is removed elsewhere; the active one's sign-in deleted
  elsewhere ends its session, and it stays active with none; one stored
  elsewhere while it holds no session opens one. What is open and last
  viewed it holds as another context last wrote them readably: text that
  does not read as what its key keeps, and a deletion, leave what it shows
  as it is, where they emptied it.
- Protocol is pinned at protocol#137:
  - Produced bytes held whole in memory are made by the free function
    `byteSourceOf(_:)`, the name `client/surface.json`'s `byteSource` module
    gives every SDK. No release had another name for it.
  - A held file states one length for its whole upload: the size it has
    when the upload begins, which `started` and every `progress` report
    state. A later sending, a resend or the one after a renewed
    credential, that opens it and finds another size fails the upload unsent
    again, as `TransportError` `.error` told to the transport's failure
    listeners ("is N bytes, not the M it states"). No release sent a held
    file otherwise.
  - **Breaking:** `XynologBrowser.signOut` and `removeKb` refuse an id the
    registry holds no entry of and no sign-in is stored for with
    `UnknownKbError`, which names it, and change nothing it holds or keeps.
    A sign-in stored for an id it holds no entry of is forgotten, and a
    sign-out revokes it, as any other is. Both accepted every id.
- **Breaking:** a registry's `errors()` is `Events<SessionError>`, as in the
  other SDKs. A change of its storage it cannot read is said as
  `session.auth-failed`, as C#'s registry says it, and a sign-in it cannot read
  as it activates a knowledge base as `session.construct-failed`, as a session
  it cannot build is; each carries what the storage said. What a session's
  arrival cannot write is said nowhere, as in every other SDK: `close()` still
  raises the first of what the registry said or its work failed with.
- **Breaking:** `SessionError.kbId` is a `String?`: nil for a change of the
  registry's own storage, which is no knowledge base's.
- A request to the issuer, or to the gateway for its resource metadata or
  whom a token names, that gets no answer says why: `The issuer did not answer
  within 30000ms`, `OIDC discovery did not answer: …`, as the other SDKs say
  it, where it said only that it did not answer.
- A kind of id's rule reads `\S` from the table's white space, ECMA-262's,
  generated where the generator held its own list of it.
- A request the SDK's own deadline ends says the deadline, as the other SDKs
  do: `GET /api/users/me got no answer within 30000ms`, where it said
  `got no answer: RequestDeadline()`. An answer's body not read by then says
  `got no answer within …ms` (it said `answered invalid …: RequestDeadline()`),
  a resource's bytes `could not finish within …ms`, an emit
  `/bus/emit got no answer within …ms`, and an HTTP discovery read
  `the document was not served within …ms`.
- The corpus walk reads each payload as the bus reads what it receives:
  through the table, a stamp the schema does not name left out. The failure
  whose code no client knows (`failure-codes.json`, `not-invented-yet`) is
  read without its code, as every SDK's typed reader reads it and OCaml's
  walk holds, where the walk listed it as a payload the type refuses.
- **Breaking:** `Transport` carries a request's and an emit's trace. A custom
  transport implements `emit(channel:payload:scope:correlationId:trace:)`
  and `request(operation:payload:trace:enqueued:)`:
  - `trace` is the trace the frame is sent in, or `nil` for none;
  - `request` gives the reply's `ReceivedFrame`, with the trace it arrived
    in, where it gave the payload alone;
  - `enqueued` is told once the request is handed to the wire.
  The bus sends in the trace of the caller's active span, as its
  `traceparent` and `tracestate`, where `HttpTransport` parented on the
  active span. A
  worker sends a claim in none, and a held job's messages and commits, and
  the failure of a job whose params are not its job type's, in the job's
  trace, over any transport: only `HttpTransport` carried a trace before.
  `HttpTransport.emit` states each argument, where `scope` and
  `correlationId` defaulted to `nil`.
- **Breaking:** Protocol is pinned at protocol#136, and `ByteSource` is an
  enum of two kinds: `.held(URL)`, a file the host holds, at a file URL, and
  `.produced(open:length:)`, the source of 0.8.2's protocol#134 entry below.
  `byteSourceOf(_:)` makes a produced one. Each sending of a held file
  opens it afresh with `FileHandle`, reads it from the first byte, and closes
  it however the sending ends. Its stated length is its size when the upload
  begins, so a file that grows or shrinks mid-send fails as a length that
  is not its stated one. A held URL that is not a file URL, or a file that
  cannot be opened or read, ends the upload unsent again: `TransportError`
  `.error`, with the file's own error as its `cause` where there is one. A
  close that fails changes nothing of the upload, and is told to the
  transport's failure listeners as `.error`. An upload reports `started`
  once its first sending has opened its source, so a held file's size is its
  total, read with `fstat` from the file opened. A held file that cannot be
  opened, or that is not a regular file, a directory among them, on every
  platform alike, has no size: its upload reports
  `started` with no `totalBytes`, in a `content.put` span with no
  `content.size_bytes`, then its failure.
- **Breaking:** the testing kit builds no timing record of its own.
  `TestSessionOptions` takes the caller's `clientTiming` and
  `transportTiming`, with no default, as `HttpSessionFactory` does, and
  `ScriptedSessions` takes both ahead of `clock`. A test session's client
  keeps `clientTiming`, and its renewals back off by `transportTiming`'s
  `reconnectMs`. The timing census holds the testing kit to this as it holds
  the library.
- Protocol is pinned at protocol#134:
  - `RequestFailureCode` (a `BusRequestErrorCode` or a `TransportErrorCode`)
    is why a request failed, and `DelegationFailureCode` (one of those, or a
    `JobErrorCode`) is why a delegated job's follower ended without its
    result. Each has a case per vocabulary, reads and writes as the code's
    text (`code`), and is made from each vocabulary's code
    (`RequestFailureCode(.busTimeout)`). A `RequestFailure`
    (`BusRequestError`, `TransportError`) gives its `requestFailureCode`, and
    a `DelegationFailure` (`JobError`, `BusRequestError`, `TransportError`)
    its `delegationFailureCode`.
  - `RetryContext.follow`, the table's `follow` rule, is asked about the code
    a request failed with (`retryable(…, code:)`). `RetryRules` requires
    `follow`.
  - **Breaking:** a follower whose ask for its job's status fails asks again
    at its next `jobStatusPollMs` only when `retryRules.follow` names the code
    (`bus.timeout`, `bus.peer-unavailable`, `rate-limited`, `unavailable`).
    Any other failure ends `mark.delegate` and `yield.delegate` with that bus
    or transport error, and the job is not cancelled. It used to ask again
    after any bus or transport failure.
  - **Breaking:** `XynologBrowser.setActiveKb` and `signIn` refuse an id the
    registry holds no entry of with `UnknownKbError`, which names it (`kbId`)
    and has no code, and change nothing it holds or keeps. They threw
    `BusRequestError(.busNotFound)`.
  - **Breaking:** `BrowseFilesResponse` is gone, as it is from Protocol.
    `browse.files` returns `BrowseDirectoryResultResponse`, which now refuses
    a member its schema does not state.
  - `BrowsePanelOpenEvent` states `anchorRect`, an `AnchorRect`.
  - **Breaking:** an upload's bytes are a `ByteSource`, generated from
    Protocol's `client/types/ByteSource.json`: `open`, which opens them afresh
    as a `ByteStream`, and `length`, an `Int64?` stated when it is known.
    `byteSourceOf(_:)` makes one of bytes held whole. `PutBinaryRequest`'s
    `file` is one, where it was `Data`, so `PutBinaryRequest` is `Sendable`
    alone, no longer `Codable`, `Equatable` or `Hashable`, and `putBinary` and
    `yield.resource` take no bytes but a source. Each sending of an upload
    opens its source afresh, a resend and the one after a renewed credential
    too, and disposes what it opened. One whose source states no length is
    sent with no `Content-Length`, and its reports, its span's
    `content.size_bytes` and its bus log line's `sizeBytes` state no size.
    What an upload reports sent is its source's bytes, where it was the whole
    request, and its last such report is all of them: an empty source reports
    `started`, then 0. A source that fails ends its upload unsent again: a read
    of it that throws, or bytes other than the length it states, which the SDK
    checks itself. The upload throws `TransportError` `.error`, told to the
    transport's failure listeners, with the source's own error as its new
    `cause`.
- **Breaking:** A claimed job whose params are not its job type's is
  never run: `MarkJobParams` for `mark`, `GenerationJobParams` for `yield`,
  with the dispatcher's `resourceId` and `schema` left out. `Claims` fails
  it at once with `job:fail`, as `.deterministic`, with "the params of a
  `<jobType>` job are not `<schema>`'s: " and the first fault as its error.
  It sends no `job:start`, hands the job to no one, and claims again
  (Protocol's WORKER-CONTRACT R3). A `yield` job's `annotationId` is read
  from its `GenerationJobParams`, not from a `context` member by name.
- **Breaking:** every request waits the timing its caller resolved. `Timings`
  no longer has `busRequestTimeoutMs`, `invalidationWindowMs`, `jobSilenceMs`,
  `jobStatusPollMs`, `emitRetry`, `httpRequestTimeoutMs`,
  `streamOpenTimeoutMs`, `reconnectMs`, `lingerMs`, `seenEventIdsCount` or
  `lazyRemoveMs`: `ClientTiming()` and `TransportTiming()` are their one
  value. Each maker takes the record, required, where it took it optionally
  or not at all: `XynologClient(timing:)`, `XynologClient.fromHttp`,
  `HttpTransport`, `sessionFromKept` and `HttpSessionFactory` (no longer
  defaulted); `Bus(_:timing:clock:)`, a `ClientTiming` in place of
  `busRequestTimeoutMs: Int?`; `Cache(timing:clock:fetch:)` and
  `Cache(persister:timing:clock:fetch:)`, a `ClientTiming`;
  `describeConnection` and `completeSignIn`, `clientTiming:` and
  `transportTiming:`; and `timing:`, a `TransportTiming`, at `signInDevice`,
  `signOut`, `renewKept`, `whoAmI`, `beginAuthorization`,
  `completeAuthorization`, `beginSignIn`, `ServiceToken`, `AgentToken` and
  `httpDiscovery`. A caller's `httpRequestTimeoutMs` now reaches every
  request Protocol says it bounds, where these waited the table's value: an
  issuer's discovery, every grant, refresh and revocation and the device flow,
  a service token's requests, an agent's and a session's "who a token is",
  `whoAmI`, a launcher discovery read, and the description of the connection
  after a redirect sign-in. That description's bus request waits the caller's
  `busRequestTimeoutMs`, and a kept session's renewal backoff starts from its
  transport's `reconnectMs`. A `Bus`'s request given no `timeoutMs:` waits its
  `ClientTiming`'s `busRequestTimeoutMs`, as a client's `wire` waits the
  client's.
- **Breaking:** `CacheState` and `JobEvent` are generated from Protocol's
  `client/types/CacheState.json` and `client/types/JobEvent.json`, and their
  cases' values are labelled: `.ready(value:)` and `.failed(error:)`;
  `.created(data:)`, `.progress(data:)`, `.failed(data:)`, `.refused(data:)`
  and `.complete(data:)`. A refused frame is a `JobEventRefusedData`, where it
  was a `RefusedFrame`. `JobEvent` is `Codable`, `Equatable` and `Hashable`
  where its completion is. Their own census is gone.
- **Breaking:** `ContentStream` is gone. `getBinaryStream` and
  `browse.resourceRepresentationStream` give a `ResourceRepresentationStream`,
  generated from Protocol's `client/types/ResourceRepresentationStream.json`:
  its `stream` is the bytes, a `ByteStream` iterated and disposed as the
  `ContentStream` was, and its `contentType` their media type.
- A key credential's grant states its `grant_type` as the generated
  `ClientSecretFormGrantType`, as the secret's form does, where it wrote the
  value by hand.
- `SearchState` is generated from Protocol's `client/types/SearchState.json`:
  its members are `var`s, it has a public `init(results:isSearching:)`, it is
  `Codable` where its result is (it was only `Encodable`), and `Equatable` and
  `Hashable` where its result is, and it refuses a member the schema does not
  state. Its own census is gone.
- `Delivered` holds Protocol's Delivered's members: its payload,
  `correlationId`, `scope`, `userId` and `trace`, each absent when the frame
  carries none. It held `frame`, the frame as it came, and a computed
  `userId`. A reader of the frame as it came reads the transport's frames.
- `Delivered` is generated from Protocol's `client/types/Delivered.json`: its
  members are `var`s, it has a public `init`, it is `Codable`, `Equatable`
  and `Hashable` where its payload is, and it refuses a member the schema
  does not state. Its own census is gone.
- `TestSessionOptions`' `kb` may be left out: a test session given none is
  with `OptionDefaults.testingCreateTestSessionKb`, test-kb at
  `http://localhost:4000`.
- The sign-in store reads each entry with `readAs(SignIn.self, …)`, held to
  the Required table's `SignIn`, as every SDK does: an entry with a fault as
  Protocol's `SignIn` states it, such as an empty access token (an
  `AccessToken` is at least one character), is no sign-in.
- **Breaking:** `StoragePersister`, and the client's kept queries, hold each
  stored value to the Required table before it is decoded, as every SDK holds
  it: a value with a fault as its type's shape states it, such as a
  resource's `description` that is null where its schema allows only a text,
  or an empty `identifier` list, which its decoder took, is an entry the cache
  never kept. What is decoded is the value as the table reads it. A value's
  shape is its type's component schema (an id among them), an array of its
  item's shape, or only a text, a boolean, an integer or a `Double`.
- **Breaking:** `StoragePersister`'s `Value` is `Held`, a shape of the
  protocol, and a persister of any other value type does not compile, as in
  Rust: every type generated from a component schema, an id among them, is
  `Held` as that schema, an array as an array of its item's shape, and
  `String`, `Bool`, the integers and `Double` as only that kind. `Shape`,
  what a `Held` type is held to, is public, and only the SDK makes one. The persister no
  longer reads a type's name to find its shape, and no longer traps.
- A map whose schema names its keys by a schema of their own is keyed by that
  schema's type: `InferenceSpec.providers` is a
  `[InferenceProvider: Provider]`, and `ServiceTelemetryTelemetry.sdk` is
  keyed by `ServiceTelemetryTelemetrySpansItemServicesItem`. Each is
  `CodingKeyRepresentable`, so a dictionary keyed by one is written as an
  object.
- Each `DiscoveryAbsentReason` case says what it means, as
  `client/discovery-absent.json` says it.
- What browsing files, gathering a resource's context, searching for a match
  and a session opened over a kept sign-in take for an option left out is
  `OptionDefaults`. The values are as they were.
- What a worker says of itself and of its claims is the generated client
  types: `ClaimRefusal` (its text is `message`, where it was `detail`),
  `WorkerVitals` with its `WorkerActiveJob`, and `HeldJobStall` (its
  `silentForMs` and `thresholdMs`), where `Claims` declared its own. A vitals
  stamp is the RFC 3339 string the wire carries, to the millisecond.
- A held job keeps the `HeldJobRecord` its claim handed it, as `record`, and
  its `jobId`, `jobType`, `resourceId`, `params`, `completedUnits`,
  `unitCursors`, `retryCount` and `maxRetries` are the record's members, read
  through it.
- A held job's `trace`, and a received frame's, is the generated
  `TraceCarrier`, where it was a `[String: String]` of its members.
- A relayed frame's trace is held to the table before it is read as a
  `TraceCarrier`, and a carrier the table refuses is ignored whole: one with
  an empty `tracestate`, for one, no longer continues its `traceparent`.
- A held job's checkpoint, failure and cancellation take the types Protocol
  states for what each one says: `checkpoint(_ checkpoint: JobCheckpoint)`,
  in place of `checkpoint(completedUnits:unitCursors:)`;
  `fail(_ message: String, failure: JobFailure?)`, in place of
  `fail(_:failureClass:completedUnits:unitCursors:)`; and
  `cancel(_ reached: JobReached?)`, in place of
  `cancel(completedUnits:unitCursors:)`.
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
- Two failure vocabularies are named as every SDK names them, from the error
  codes' shared table: `SpanRefusal`, where it was `SpanRefusalErrorCode`
  (`SpanRefusedError.reason`), and `IdentityUnverifiableReason`, where it was
  `KbIdentityErrorCode` (`IdentityUnverifiableError.reason`).
- `PutBinaryRequest` is the type of Protocol's
  `client/types/PutBinaryRequest.json`, where it was the SDK's own: `Codable`
  and `Hashable` as every generated type is, its four required members `var`s
  where they were `let`s, and its initializer names `language` before
  `entityTypes`. `entityTypes` is a `[String]?` and `generator` a
  `OneOrMoreAgents?`, absent by default, where they were a `[String]` and an
  `[Agent]` defaulting to empty. An upload sends `entityTypes` when it is
  present and not empty, as it sent it when not empty, and `generator` as the
  JSON of its value: what an `[Agent]` sent, as an array, is sent of `.list`
  of it.
- A resource's bytes, read whole, are a `ResourceRepresentation`, the type of
  Protocol's `client/types/ResourceRepresentation.json`, where they were the
  SDK's own `Content`: `browse.resourceRepresentation` and
  `ContentTransport.getBinary` answer one, made by
  `ResourceRepresentation(data:contentType:)`, and its bytes are its `data`,
  where they were `bytes`.
- `browse.engines()` is a `Cached<EnginesWithLimits>`, the type of
  Protocol's `client/types/EnginesWithLimits.json`, whose `EngineWithLimits`
  is `Codable` and `Hashable` as every generated type is, where the SDK's own
  was only `Encodable`.
- `Binary`, the type of Protocol's bytes held whole, is `Data`, where it was a
  `String`, and `ResourceUpload`'s `file` is one.
- `RetryBudget` is the model of Protocol's `client/RetryBudget.json`:
  `Codable` and `Hashable`, its members `var`s.
- `ResourceUpload.file` is a `Binary`, the type of Protocol's bytes held
  whole, which is a `String`.
- The keys a registry keeps what it keeps under, and the prefixes of the
  keys made per knowledge base, are generated from Protocol's
  `session/stored.json`, with the names and values they had
  (`knowledgeBasesKey`, `pendingAuthorizationKey`, …).
- A model's members are in its schema's order, as the other SDKs hold them,
  and so are its initializer's arguments and the members it writes: a call
  names them in that order (`JobProgress(percentage: 50, message: …)`),
  where it named them in the order of their names.
- The items of a union's member that is a list are the union's type and
  `Item`, as the other SDKs name them (`ResourceDescriptorContextItem`),
  where they were `ResourceDescriptorContextListItem`.
- A union's member that is an object of no named member, and holds any, is
  its `object` case, as Typing names its variant
  (`ResourceDescriptorContext.object`), where it was `empty`.
- A union is decoded as the one member that admits a value, by what each
  member's schema states, where one whose schema names no `discriminator`
  was decoded as the first member that decoded. A value that no member
  admits, but that one member names by its kind and the values it states, is
  refused for what is wrong with it as that member; one that none names is
  refused.
- A union every member of which is text is a `String`, as a bus event's
  `id` (`BusEventMessage.id`) is, where it was an enumeration of its members
  that read every value as the first.
- A member that holds null where its schema does not allow null is refused
  as malformed, where it was read as absent.
- `GetAnnotationsResponse.motivation` is a `Motivation?`, where it was a
  `Stated<Motivation>`. Protocol no longer allows it to be null: a null for it
  is refused as malformed.
- The smelter's and the weaver's health name how far they have followed the
  record as `FollowerFollowing`, the type Protocol states, in place of
  `SmelterHealthFollowing`, `WeaverHealthFollowing` and their `…Sweep` types.
- `OpenResource` is the type Protocol states: its `openedAt` is an `Int`, and
  its initializer takes its members in their alphabetical order.
- `PendingAuthorization` is the type Protocol states: its members are
  variables, its `issuer` is public as `PendingAuthorizationIssuer`, and its
  initializer takes its members in their alphabetical order.
- `LastEventIds` is keyed by `ResourceId`, as Protocol keys it, in place of
  `String`. Each id (`ResourceId`, `AnnotationId`, `JobId`, `UserId`) is an
  `Identifier`, which is `CodingKeyRepresentable`: a dictionary keyed by one
  is a JSON object, and a key its kind's rule refuses is no key.
- Every type Protocol states is `Hashable`, and so is `JSONValue`.
- A method's options are the types Protocol states for them:
  `job.claim(ClaimOptions)` in place of the accepts and `WorkerTiming`,
  `job.pollUntilComplete(_:options: JobPollOptions?, onStatus:)` in place of
  `intervalMs` and `timeoutMs`, `match.search(…, options: MatchSearchOptions?)`
  in place of `limit` and `useSemanticScoring`, and
  `yield.createFromToken(CreateFromTokenOptions)`.
- `browse.resources` takes `BrowseResourcesRequest?` and `match.resources`
  takes `ResourceSearchFilters?`, in place of `ResourceFilters`. Filters that
  send the same request share one live query.
- A failure a bus request is answered with is read as `CommandError`.
- What a caller leaves out of these options is not sent, and the service's
  own default applies (protocol#109): `browse.resources` and
  `match.resources` no longer send a `limit` of 100 and an `offset` of 0,
  `gather.annotation` no longer sends a `contextWindow` of 2000, nor an
  `options` member when it is given none, and `match.search` no longer sends
  `useSemanticScoring` true. Its `limit` is still 10 when none is stated.
- `stateDir(system:home:…)` takes Protocol's `System`, where it took the SDK's
  own `Platform`.
- Discovery's types are the ones Protocol states: `parseDiscoveryDocument`
  returns `DiscoveryState`, a `DiscoveryTransport` reads a `DiscoveryRead`
  (`.discoveryAbsent`, `.discoveryManaged` or `.discoveryUnchanged`, where it
  was `.state` or `.unchanged`), and `subscribeDiscovery` yields
  `DiscoveryDiff`, which is `Codable` and `Hashable`. `Absent`, `Managed` and
  `Unchanged` are `DiscoveryAbsent`, `DiscoveryManaged` and
  `DiscoveryUnchanged`.
- `UploadProgressStarted` and `UploadProgressProgress` state `totalBytes`
  only when the upload's source states its length (protocol#121), so it is an
  `Int?`.
- What a caller may set of the timing is two types generated from Protocol's
  `client/timing.json`, `ClientTiming` and `TransportTiming`, each member the
  entry its name says. `XynologClient` takes `timing: ClientTiming`, in place
  of `followTiming:`, `invalidationWindowMs:` and `busRequestTimeoutMs:`, and
  `FollowTiming`'s `silenceMs` and `statusPollMs` are its `jobSilenceMs` and
  `jobStatusPollMs`. `TransportTiming`'s `httpRequestMs` and `streamOpenMs` are
  `httpRequestTimeoutMs` and `streamOpenTimeoutMs`, and its `emitAttempts`,
  `emitInitialDelayMs` and `emitMaxDelayMs` are `emitRetry`, a `RetryBudget`.
  Its initializer takes its members in the table's order, and none as `nil`.
- `XynologClient.fromHttp`, `sessionFromKept` and `HttpSessionFactory` take
  `clientTiming:` and `transportTiming:`, what the client and the transport of
  each keep.
- The client assertion's type and lifetime, which a service token's
  assertion carries, are generated from Protocol's
  `session/client-assertion-cases.json`. Their values are unchanged.
- **Breaking:** a component schema whose value is a text, a number, bytes, a
  list or a map is a type of its own, no longer a `typealias` of what it
  holds: `AccessToken`, `Binary`, `ContentFormat`, `CursorsPath`,
  `EnginesWithLimits`, `EphemeralEventId`, `HttpStatus`,
  `Image`, `KbDid`, `LastEventIds`, `PersistedEventId`, `ReplyEventId` and
  `RunInstance`. Each holds its value as `value`, is made with `init(_:)`, and
  is coded as that value. Each is `Held` as its own schema, where it was held
  only as its kind: a `StoragePersister` of one holds a stored value to that
  schema, so an empty `AccessToken`, or an `HttpStatus` below 100, is an
  entry the cache never kept. `StoredSession.access` is an `AccessToken`,
  `ResourceRepresentation.data` a `Binary`, `browse.engines()` gives an `EnginesWithLimits`, and the stream
  places a `LastEventIds` holds are `PersistedEventId`s.
- A test cancels an upload while its connection is stalled, the gateway
  having read the request's head and 64 KiB of a 32 MiB body and nothing
  more, and holds that the upload releases its source's opening while the
  gateway still holds the connection.
- The clock cases settle once the case's executor has nothing ready and the
  network owes the client nothing, as the state cases settle. They settled
  once eight looks, 5 ms apart, found nothing new, which a loaded host could
  pass before an answer arrived. The SDK counts its waits on the network,
  each answer's head and body, begun, ended with it or without it, and
  cancelled and not yet ended, for a test that binds a count; an application
  binds none. Each case's gateway counts the requests it heard and how it
  answered each, and the case compares the two.
- The corpus walk holds each number written back to the text ECMA-262's
  Number::toString writes for it (protocol#153): `3`, not `3.0`; `0.5`, not
  `0.50`. It compared a number with a fraction by value.
- The worker conformance driver runs each job in a `job:{jobType}` span
  carrying `job.id`, opened in the trace the job states and ended once the
  driver has settled the job, as the other eight SDKs' drivers do.
- **Breaking:** every JSON the SDK writes, not only what it sends the
  gateway, writes each number as ECMA-262's Number::toString writes it
  (protocol#153): a stored value, a kept query's cache document, the sign-in
  store, a bus log line and the conformance driver's output lines write
  `1e-7` where they wrote `1e-07`, and `0` where they wrote `-0`. `wireJSON`,
  the one writer of that JSON, is public.
- **Breaking:** a NaN or an infinity, which JSON holds no text for (RFC 8785),
  is refused with JSONEncoder's `EncodingError` wherever the SDK writes JSON.
  A `number` member's on an emit and in a request's body, a double in an
  emit's open payload, before the gateway is sent anything, and a stored
  value's were refused so already, which a test now holds; a bus log line of
  one is not written. A kept cache's value was not: `Cache.set`, `Cache.patch`
  and `StoragePersister.store` took a value that could not be written, the
  cache held it, and what was kept went on holding the value before it, with
  nothing said. They now throw, as `Cache.remove` does for a key that cannot
  be written, and refuse such a value in the call that puts it in, leaving the
  cache and what it keeps unchanged; a kept cache's fetch whose answer cannot
  be written fails with that error. A cache with no persister keeps nothing,
  and refuses nothing. The sign-in store is written in the one layout every
  SDK writes, the text Protocol states (protocol#160): each object's members
  sorted by UTF-16 code unit at every depth, as RFC 8785 sorts them, two
  spaces of indentation a level, a member as `"key": value`, `{}` and `[]`
  when empty, each number by the rule, each string as JavaScript's
  `JSON.stringify` writes it (DEL, U+2028 and all beyond ASCII as they are),
  and one newline at the end. It was written as Foundation's pretty printer
  writes, `"key" : value`, its keys sorted as Foundation sorts them and its
  strings escaped as JSONEncoder escapes them. The store's tests run
  Protocol's `layout` table: the text written for each document, and each file
  the store never writes over.
- A read of the sign-in store fails on a file that is no document, one that
  holds a number no double holds (`1e400`) anywhere among them, as Protocol
  now states (protocol#168); the store's read refused it already, and its
  tests check that each `layout` row it never writes over is not read
  either. Forgetting a stack held as JSON `null` removes it, as before.
- The SDK now depends only on OpenTelemetry's `opentelemetry-swift` 3.0.0,
  which again holds `OpenTelemetryApi` and `OpenTelemetrySdk`.
  `opentelemetry-swift-core` is no longer a dependency; OpenTelemetry has
  paused its development. `grpc-swift` and `swift-metrics` also go: they came
  in only through `opentelemetry-swift` 2.6.0. An application that depends on
  `opentelemetry-swift-core` itself has to move to `opentelemetry-swift`
  3.0.0 as well, because the two packages have modules with the same names.

### Fixed

- `ScriptedTransport` marks each frame it carries as the HTTP transport marks
  one it receives, in a `bus.recv:{channel}` span in the trace the frame was
  sent under, and delivers it in the trace the HTTP transport would. A reply,
  sent under none, is in the trace its arrival began when the installed tracer
  records that span, so a job held over the testing kit is in that trace, and
  a parent-based sampler records what is done for it. It delivered a reply in
  no trace and began no span for it, so the job held was in an unsampled
  trace of its own and none of its spans was recorded.
- A frame whose `traceparent` has a version that is not hex
  (`zz-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01`) no longer
  stops the process. The SDK now reads a carried trace itself, as W3C trace
  context does (§ 3.2, § 3.3), on receipt and in `continuing(_:_:)` alike.
  OpenTelemetry 2.6.0's reader force-unwrapped that version and is no longer
  used. The rules it follows:
  - version `00` has exactly four fields;
  - a higher version, other than `ff`, is read as `00` for its first four
    fields when anything after its flags begins with `-`;
  - every field is lowercase hex of its exact length, so uppercase hex and a
    `+` sign no longer read;
  - an all-zero trace id or parent id is no trace.

  Anything else is no trace. A `tracestate` that does not parse is discarded
  and never affects the `traceparent`. One that parses is now continued,
  where OpenTelemetry's reader always dropped it.
- A worker holds a claim's reply to the table before reading it, as every
  reply is held. A reply that names no job is refused by its first fault
  (`a payload on job:claimed is not that channel's: …`). It used to be
  refused with the decoder's own words.
- An annotation's `created`, a knowledge base's `KbRead.at` and the worker
  driver's vitals are RFC 3339 date-times in UTC. `created` lacked its `Z`,
  and `at` and the vitals carried a time with no date.
- A session's ask of who its token is (`whoAmI`) is a read: one that got no
  answer, its connection failed or closed before any response, is sent once
  more, and never after an answer, one whose body broke off after its status
  among them (that fails as `error`). It was sent once. An agent's naming
  request is still sent once.
- The registry's removal of a knowledge base revokes the sign-in it forgets at
  its issuer, in the background and as a best effort, as its sign-out does.
- An annotation written into a resource's annotation list that the list lacks
  adds one to the list's `total`; one the list holds leaves it. The total
  stayed what the gateway answered.
- A held job whose claim's reply carried no trace runs in a fresh trace of its
  own, which its `trace` states, and sends every message in it, the failure
  the SDK sends for params that are not its job type's among them. It took
  the trace of whatever span was active, and stated none.
- The HTTP transport's spans read the trace they continue as the wire carries
  it, W3C's `traceparent`, whatever propagator the process installed: a frame
  received, and so a held job, is in the trace it was sent under. Under a
  propagator that reads no `traceparent`, each began a fresh trace.
- A transport span the installed tracer's sampler drops stays where it was
  begun: a child of the trace it continues, unsampled where that one is, or
  the root of a fresh unsampled trace. OpenTelemetry's SDK gave such a span
  the active span's trace, or a fresh one, whatever parent it was given, so a
  job whose reply was sent under an unsampled trace left it.
- The bus log writes a frame a connection a handoff retired delivered, while
  it lingers, once more after its `RECV` line: a `LINGER` line, the table's
  head with the frame's channel, and `service-telemetry/log-lines.json`'s
  `lingerNote`. It wrote no such line. Every line's op is the generated
  `BusOp`, its head the table's `line` and its parts the table's `parts`, in
  their order, each with its first `characters`. An upload's `PUT` line and a
  read's `GET` line carry the first eight characters of the id of the trace
  the upload or read is in, as every other line does; they carried none.

### Removed

- `ResourceFilters` and `WorkerTiming`: `BrowseResourcesRequest`,
  `ResourceSearchFilters` and `ClaimOptions` say what they said.
- `FollowTiming`: `ClientTiming` says what it said.
- `Stated` is removed. No member of Protocol is both optional and nullable, so
  a model's optional property is an optional, absent when `nil`.

## 0.8.1

### Added

- The distribution carries a `.spi.yml`, so the Swift Package Index hosts
  the DocC documentation of `Xynolog` and `XynologTesting`.
- The README reads as the package's front page: what the SDK is, how to
  install it (by `xynolog/sdk-swift`'s URL, taking releases up to the next
  minor), and a first program before connecting, signing in and the eight
  verbs. How to work on the SDK moved to the repository's CONTRIBUTING.md,
  which the README's last line links to.
- The README links to the repository's files at the release's tag, so its
  links resolve wherever the Swift Package Index shows it and show the
  files as of the release.
- The distribution's README is this README, as of the release, in place of
  a short page that pointed at it on `main`: the Swift Package Index shows
  the package's whole README.

### Changed

- The README's coverage badge reads the package: `make test-swift` exports
  the tests' coverage with `Scripts/coverage.sh`, which leaves out the build
  directory wherever its link leads, and CI uploads it to Codecov.
