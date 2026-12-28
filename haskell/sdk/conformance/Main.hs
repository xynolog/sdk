{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Main (main) where

import Control.Concurrent (yield)
import Control.Concurrent.Async
import Control.Concurrent.MVar
import Control.Concurrent.STM
import Control.Exception
import Control.Monad (forM_, unless, void, when)
import Data.Aeson hiding (decode)
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Base64 qualified as Base64
import Data.ByteString.Char8 qualified as Char8
import Data.HashMap.Strict qualified as HashMap
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, isJust)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Data.UUID.Types qualified as UUID
import Data.UUID.V4 qualified as UUID
import DriverProtocol
import Network.HTTP.Client (defaultManagerSettings, noProxy)
import OpenTelemetry.Attributes (toAttribute)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Metric qualified as Metric
import OpenTelemetry.Trace qualified as Trace
import OpenTelemetry.Trace.Core qualified as TraceCore
import Streaming.Prelude qualified as Stream
import System.Directory (createDirectory, getTemporaryDirectory, removeDirectoryRecursive, renameFile)
import System.Environment (getArgs, lookupEnv)
import System.FilePath (takeFileName, (<.>), (</>))
import System.IO
import System.Random (randomRIO)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.Claims (jobClaimChannels, jobCommitChannels)
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Gateway qualified as Gateway
import Xynolog.Http qualified as Http
import Xynolog.Job qualified as Job
import Xynolog.Retry qualified as Retry
import Xynolog.StateValue qualified as State
import Xynolog.Telemetry qualified as Telemetry
import Xynolog.Timing.Settings qualified as Timing
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.WireJson (readJson)
import Xynolog.Worker qualified as Worker

-- | The job the worker holds, the context in which its span is the current one,
-- and whether an operation is ending it.
data ActiveJob = ActiveJob Worker.SomeHeldJob Context.Context (TVar Bool)

data Driver = Driver
  { connection :: TVar (Maybe Http.HttpTransport),
    credential :: TVar (Maybe Text),
    holds :: TVar (Map.Map ResourceId [IO ()]),
    reporters :: TVar [Async ()],
    jobs :: TVar (Map.Map Integer (Async ())),
    output :: MVar (),
    fatal :: TMVar SomeException,
    pool :: Http.HttpClient,
    time :: Retry.RetryOptions,
    reported :: TVar (Maybe Transport.ConnectionState),
    workerMode :: Bool,
    -- | The client over the connection, of a worker's driver.
    workersClient :: TVar (Maybe Client.Client),
    -- | The worker, from the first claim on: a later client is given it too.
    made :: TVar (Maybe Worker.Worker),
    claims :: TVar (Maybe Worker.Claims),
    currentJob :: TVar (Maybe ActiveJob),
    -- | The waits a worker's claiming is told, as the open's timing states them.
    claimWaits :: TVar ClaimOptions,
    -- | The driver's own directory, where each file an upload holds is kept under its name.
    heldFiles :: FilePath
  }

-- | The job as a claimed line reports it: its record, and its description
-- as its verb's.
heldJobOf :: Worker.HeldJob result -> ConformanceHeldJob
heldJobOf job =
  ConformanceHeldJob
    { conformanceHeldJobJobId = heldJobRecordJobId record,
      conformanceHeldJobJobType = heldJobRecordJobType record,
      conformanceHeldJobResourceId = heldJobRecordResourceId record,
      conformanceHeldJobParams = heldJobRecordParams record,
      conformanceHeldJobAttempt = heldJobRecordAttempt record,
      conformanceHeldJobCompletedUnits = heldJobRecordCompletedUnits record,
      conformanceHeldJobUnitCursors = heldJobRecordUnitCursors record,
      conformanceHeldJobRetryCount = heldJobRecordRetryCount record,
      conformanceHeldJobMaxRetries = heldJobRecordMaxRetries record,
      conformanceHeldJobDescription = case Worker.description job of
        Worker.MarkDescription params -> ConformanceHeldJobDescriptionMarkJobParams params
        Worker.YieldDescription params -> ConformanceHeldJobDescriptionYieldJobParams params
    }
  where
    record = Worker.heldJobRecord job

say :: Driver -> ConformanceDriverLine -> IO ()
say driver line = withMVar (output driver) $ \() -> writeLine line

opened :: Driver -> IO Http.HttpTransport
opened driver = readTVarIO (connection driver) >>= maybe (throwIO (Misuse "No transport is open")) pure

reportState :: Driver -> Transport.ConnectionState -> IO ()
reportState driver state = withMVar (output driver) $ \() -> do
  changed <- atomically $ do
    before <- readTVar (reported driver)
    writeTVar (reported driver) (Just state)
    pure (before /= Just state)
  when changed (writeLine (ConformanceDriverLineState (MkConformanceDriverLineState (connectionStateText state))))

-- Registration completes inside each public scoped subscription, before its
-- operation is acknowledged and the harness can publish the first event.
reporter :: Driver -> (IO () -> IO ()) -> IO ()
reporter driver action = mask $ \restore -> do
  ready <- newEmptyMVar
  worker <-
    async $
      restore (action (putMVar ready ())) `catch` \(problem :: SomeException) -> do
        case fromException problem :: Maybe SomeAsyncException of
          Just _ -> pure ()
          Nothing -> atomically (void (tryPutTMVar (fatal driver) problem))
        throwIO problem
  atomically (modifyTVar' (reporters driver) (worker :))
  result <- restore (race (takeMVar ready) (wait worker)) `onException` cancel worker
  case result of { Left () -> pure (); Right () -> throwIO (Misuse "Reporter ended before registering") }

-- | Those of a case's timings that name members of a record.
membersOf :: (ToJSON record) => record -> Object -> Object
membersOf record = case toJSON record of
  Object fields -> KM.filterWithKey (\name _ -> KM.member name fields)
  _ -> error "a record of timings is not an object"

-- | Every wait a claim's options hold.
everyWait :: ClaimOptions
everyWait = ClaimOptions (Just 0) (Just 0) (Just 0) (Just 0) (Just 0)

-- | Closes the client that is open, as that of a worker whose token is gone:
-- its claims go with it, and the worker, with the job it holds, does not.
leave :: Driver -> IO ()
leave driver = do
  atomically (writeTVar (claims driver) Nothing)
  atomically (swapTVar (workersClient driver) Nothing) >>= mapM_ Client.dispose
  readTVarIO (connection driver) >>= mapM_ Http.dispose

open :: Driver -> Object -> IO Value
open driver args = do
  previous <- readTVarIO (connection driver)
  when (isJust previous) (if workerMode driver then leave driver else throwIO (Misuse "A transport is already open"))
  address <- need args "baseUrl"
  token <- need args "token"
  channels <-
    if workerMode driver
      then do
        commits <- maybe False id <$> optional args "commits"
        pure (jobClaimChannels ++ if commits then jobCommitChannels else [])
      else need args "channels"
  stated <- maybe KM.empty id <$> optional args "timing"
  -- A name no record of the driver's holds is the transport's to refuse.
  let overriding :: (FromJSON record, ToJSON record) => record -> Object -> IO record
      overriding record = either (throwIO . Misuse) pure . Timing.withOverrides record . Object
      forWorker :: (ToJSON record) => record -> Object
      forWorker record = if workerMode driver then membersOf record stated else KM.empty
      waits = forWorker everyWait
      forClient = forWorker Timing.protocolClientTiming
  timing <- overriding Timing.protocolTransportTiming (stated `KM.difference` waits `KM.difference` forClient)
  clientTiming <- overriding Timing.protocolClientTiming forClient
  decode (Object waits) >>= atomically . writeTVar (claimWaits driver)
  remaining <- newTVarIO =<< (maybe (pure []) pure =<< optional args "renewals")
  atomically (writeTVar (credential driver) (Just token))
  let renew _ = atomically $ do
        tokens <- readTVar remaining
        case tokens of
          [] -> pure Nothing
          next : rest -> writeTVar remaining rest >> writeTVar (credential driver) (Just next) >> pure (Just next)
      options =
        Http.HttpOptions
          address
          (pool driver)
          (readTVarIO (credential driver))
          renew
          (time driver)
          timing
          UUID.nextRandom
          (Set.fromList channels)
          (pure Map.empty)
          (\_ _ -> pure ())
  http <- Http.newHttpTransport options
  atomically (writeTVar (connection driver) (Just http))
  let transport = Http.transport http
      clock = Bus.BusOptions now waitUntil (UUID.toText <$> UUID.nextRandom)
  when (workerMode driver) $
    Client.newClient transport (Http.content http) Nothing clock clientTiming timing Nothing >>= atomically . writeTVar (workersClient driver) . Just
  reporter driver $ \ready -> State.watch (Transport.state transport) $ \states -> ready >> Stream.mapM_ (reportState driver) states
  reporter driver $ \ready -> Transport.errors transport $ \errors ->
    ready
      >> Stream.mapM_
        ( \problem ->
            case failure (toException problem) of Just value -> say driver (ConformanceDriverLineErrorStream (MkConformanceDriverLineErrorStream value)); Nothing -> throwIO problem
        )
        errors
  pure Null

request :: Driver -> Object -> IO Value
request driver args = do
  http <- opened driver
  name <- need args "operation"
  payload <- need args "payload"
  timeoutMs <- need args "timeoutMs"
  let bus = Bus.newBus (Bus.BusOptions now waitUntil (UUID.toText <$> UUID.nextRandom)) Timing.protocolClientTiming (Http.transport http)
      find [] = throwIO (Misuse ("Unknown bus operation " ++ Text.unpack name))
      find (SomeOperation operation : rest) =
        let (asked, answered, _) = operationChannels operation
         in if channelName asked /= name
              then find rest
              else do
                input <- either (throwIO . Misuse) pure (decodePayload asked payload)
                response <- encodePayload answered <$> Bus.request bus operation input (Just timeoutMs)
                case response of
                  Object fields -> pure (object (maybe [] (\value -> ["response" .= value]) (KM.lookup "response" fields)))
                  _ -> throwIO (Misuse "Operation answered without an object")
  find allOperations

bytesArgument :: Object -> IO Bytes.ByteString
bytesArgument args = need args "bytes" >>= either (throwIO . Misuse) pure . Base64.decode . encodeUtf8

-- | The path of the file an upload holds, kept under the name the harness gives it.
heldFile :: Driver -> Object -> IO FilePath
heldFile driver args = do
  name <- need args "file"
  unless (not (null name) && takeFileName name == name) (throwIO (Misuse ("Not a file's name: " ++ show name)))
  pure (heldFiles driver </> name)

-- | Writes a held file whole in a file beside it, then puts that in its place: a sending that has the file open
-- reads what it opened, and GHC refuses to open for writing a file it has open.
writeHeld :: FilePath -> Bytes.ByteString -> IO ()
writeHeld path bytes = Bytes.writeFile (path <.> "next") bytes >> renameFile (path <.> "next") path

-- | The upload its operation's arguments ask for. Its further files each state their length.
uploadRequest :: (Bytes.ByteString -> IO ByteSource) -> Object -> IO PutBinaryRequest
uploadRequest sourceOf args =
  PutBinaryRequest
    <$> need args "name"
    <*> (bytesArgument args >>= sourceOf)
    <*> need args "format"
    <*> need args "storageUri"
    <*> optional args "language"
    <*> (optional args "representations" >>= traverse (traverse furtherFile))
    <*> optional args "entityTypes"
    <*> optional args "sourceAnnotationId"
    <*> optional args "sourceResourceId"
    <*> optional args "generationPrompt"
    <*> optional args "originatedFrom"
    <*> optional args "instrument"
    <*> optional args "jobId"
    <*> optional args "attempt"
    <*> optional args "isDraft"
    <*> optional args "cloneToken"
    <*> optional args "archiveOriginal"

-- | The file beside a resource's display that arguments ask for, stating its length.
furtherFile :: Object -> IO PutRepresentationRequest
furtherFile args =
  PutRepresentationRequest
    <$> (Content.byteSourceOf <$> bytesArgument args)
    <*> need args "format"
    <*> need args "rel"
    <*> need args "storageUri"
    <*> optional args "language"
    <*> optional args "instrument"

upload :: Driver -> Integer -> Bool -> (Bytes.ByteString -> IO ByteSource) -> Object -> IO Value
upload driver identifier progress sourceOf args = do
  http <- opened driver
  -- The driver protocol reports the bytes sent: the upload's start and its end are its answer's.
  let notice (UploadProgressProgress sent) =
        when progress
          $ say driver
          $ ConformanceDriverLineProgress (MkConformanceDriverLineProgress (ConformanceDriverLineProgressProgress {conformanceDriverLineProgressProgressBytesUploaded = uploadProgressProgressBytesUploaded sent, conformanceDriverLineProgressProgressTotalBytes = uploadProgressProgressTotalBytes sent, conformanceDriverLineProgressProgressUpload = identifier}))
      notice _ = pure ()
  asked <- uploadRequest sourceOf args
  toJSON <$> Content.putBinary (Http.content http) asked notice

-- The same opening, with no length stated.
unsized :: ByteSource -> ByteSource
unsized (Produced {byteSourceOpen = opening}) = Produced Nothing opening
unsized held = held

perform :: Driver -> Integer -> Text -> Object -> Maybe (IO Value)
perform driver identifier operation args = case operation of
  "open" -> Just $ open driver args
  "close" -> Just $ opened driver >>= Http.dispose >> pure Null
  "set-token" -> Just $ do
    _ <- opened driver
    token <- need args "token"
    atomically (writeTVar (credential driver) (Just token))
    pure Null
  "listen" -> Just $ do
    transport <- Http.transport <$> opened driver
    channel <- need args "channel"
    reporter driver $ \ready -> Transport.frames transport channel $ \frames ->
      ready
        >> Stream.mapM_
          ( \frame ->
              case frame of
                Transport.Arrived value -> say driver (frameLine value)
                Transport.FrameRejected _ -> throwIO (Misuse "wire corpus carried a refused frame")
          )
          frames
    pure Null
  "subscribe-resource" -> Just $ do
    transport <- Http.transport <$> opened driver
    resource <- need args "resource"
    release <- Transport.subscribeToResource transport resource
    atomically (modifyTVar' (holds driver) (Map.insertWith (++) resource [release]))
    pure Null
  "release-resource" -> Just $ do
    resource <- need args "resource"
    release <- atomically $ do
      active <- readTVar (holds driver)
      case Map.lookup resource active of
        Just (release : rest) -> writeTVar (holds driver) (if null rest then Map.delete resource active else Map.insert resource rest active) >> pure release
        _ -> throwSTM (Misuse "No hold on that resource")
    release
    pure Null
  "emit" -> Just $ do
    transport <- Http.transport <$> opened driver
    channel <- need args "channel"
    payload <- BusFramePayload <$> need args "payload"
    scope <- optional args "scope"
    correlation <- optional args "correlationId"
    continuing <- optional args "continuing"
    child <- fromMaybe False <$> optional args "child"
    let emitted = Transport.emit transport (BusFrame channel correlation payload scope)
    count <- case continuing of
      Nothing
        | child -> throwIO (Misuse "child is a child of the span continuing opens")
        | otherwise -> emitted
      Just traceparent -> continued traceparent "caller" $ if child then inDriverSpan "callee" emitted else emitted
    pure (object (maybe [] (\value -> ["subscribers" .= value]) count))
  "request" -> Just $ request driver args
  "put" -> Just $ upload driver identifier False (pure . Content.byteSourceOf) args
  "upload" -> Just $ upload driver identifier True (pure . Content.byteSourceOf) args
  "upload-unsized" -> Just $ upload driver identifier True (pure . unsized . Content.byteSourceOf) args
  "upload-held" -> Just $ do
    path <- heldFile driver args
    upload driver identifier True (\bytes -> writeHeld path bytes >> pure (Held path)) args
  "resize-held" -> Just $ do
    path <- heldFile driver args
    bytesArgument args >>= writeHeld path
    pure Null
  "put-representation" -> Just $ do
    contents <- Http.content <$> opened driver
    resource <- need args "resource"
    added <- furtherFile args
    toJSON <$> Content.putRepresentation contents resource added (const (pure ()))
  "put-anchored-text" -> Just $ do
    contents <- Http.content <$> opened driver
    resource <- need args "resource"
    asked <-
      PutAnchoredTextRequest
        <$> (Content.byteSourceOf <$> bytesArgument args)
        <*> optional args "instrument"
        <*> optional args "jobId"
        <*> optional args "attempt"
        <*> need args "contentChecksum"
        <*> optional args "replaces"
        <*> optional args "language"
    toJSON <$> Content.putAnchoredText contents resource asked (const (pure ()))
  "put-message" -> Just $ do
    contents <- Http.content <$> opened driver
    within <- need args "conversation"
    turn <- need args "turn"
    asked <-
      PutMessageRequest
        <$> need args "name"
        <*> (Content.byteSourceOf <$> bytesArgument args)
        <*> need args "format"
        <*> optional args "priorTurnId"
        <*> optional args "runId"
        <*> optional args "instrument"
    toJSON <$> Content.putMessage contents within turn asked (const (pure ()))
  "put-given-text" -> Just $ do
    contents <- Http.content <$> opened driver
    asked <- PutGivenTextRequest <$> need args "madeAs" <*> (Content.byteSourceOf <$> bytesArgument args)
    toJSON <$> Content.putGivenText contents asked (const (pure ()))
  "get" -> Just $ do
    contents <- Http.content <$> opened driver
    resource <- need args "resource"
    binary <- optional args "checksum" >>= Content.getBinary contents resource
    pure (bytesAnswer (resourceRepresentationContentType binary) (binaryValue (resourceRepresentationData binary)))
  "get-stream" -> Just $ do
    contents <- Http.content <$> opened driver
    resource <- need args "resource"
    checksum <- optional args "checksum"
    Content.getBinaryStream contents resource checksum $ \(ResourceRepresentationStream chunks media) -> bytesAnswer media . Bytes.concat <$> Stream.toList_ chunks
  "graph" -> Just $ contentRead Content.getResourceGraph
  "annotations" -> Just $ contentRead Content.getAnnotations
  "conversation" -> Just $ do
    contents <- Http.content <$> opened driver
    within <- need args "conversation"
    toJSON <$> Content.getConversation contents within
  "conversation-run" -> Just $ do
    contents <- Http.content <$> opened driver
    within <- need args "conversation"
    identity <- need args "run"
    toJSON <$> Content.getConversationRun contents within identity
  "health" -> Just $ gatewayRead Gateway.healthCheck
  "status" -> Just $ gatewayRead Gateway.getStatus
  "current-user" -> Just $ gatewayRead (\operations -> Gateway.getCurrentUser operations Nothing)
  "protected-resource-metadata" -> Just $ gatewayRead Gateway.getProtectedResourceMetadata
  "media-url" -> Just $ do
    gateway <- Http.gateway <$> opened driver
    resource <- need args "resource"
    checksum <- need args "checksum"
    toJSON <$> Gateway.getMediaUrl gateway resource checksum
  "sync" -> Just $ do
    yield
    current <- readTVarIO (connection driver)
    forM_ current (\http -> atomically (State.current (Transport.state (Http.transport http))) >>= reportState driver)
    pure Null
  _ -> Nothing
  where
    bytesAnswer media bytes = object ["contentType" .= media, "bytes" .= decodeUtf8 (Base64.encode bytes)]
    contentRead :: (ToJSON answer) => (Content.ContentTransport -> ResourceId -> IO answer) -> IO Value
    contentRead readContent = do
      contents <- Http.content <$> opened driver
      resource <- need args "resource"
      toJSON <$> readContent contents resource
    gatewayRead :: (ToJSON answer) => (Gateway.GatewayOperations -> IO answer) -> IO Value
    gatewayRead readGateway = opened driver >>= fmap toJSON . readGateway . Http.gateway

theJob :: Driver -> IO ActiveJob
theJob driver = readTVarIO (currentJob driver) >>= maybe (throwIO (Misuse "No job is held")) pure

-- | Run an operation on the held job in the driver's span for the job; or,
-- given @continuing@, a W3C traceparent, in a span of its own, @elsewhere@,
-- whose parent is that trace context, as a worker's code serving something
-- else runs it.
onJob :: Driver -> Object -> (forall result. Worker.HeldJob result -> IO Value) -> IO Value
onJob driver args action = theJob driver >>= \held -> runIn held args (\some -> Worker.withHeldJob some action)

runIn :: ActiveJob -> Object -> (Worker.SomeHeldJob -> IO value) -> IO value
runIn (ActiveJob some context _) args action = do
  continuing <- optional args "continuing"
  case continuing of
    Nothing -> bracket (attachContext context) detachContext (const (action some))
    Just traceparent -> continued traceparent "elsewhere" (action some)

-- | End the held job as an action does: what the queue answered. The job's span
-- is open until then.
ending :: Driver -> Object -> (Worker.SomeHeldJob -> IO JobReply) -> IO Value
ending driver args action = do
  held@(ActiveJob _ _ busy) <- theJob driver
  bracket_ (atomically (writeTVar busy True)) (atomically (writeTVar busy False)) (toJSON <$> runIn held args action)

-- | Run @action@ as code serving something else runs it: in a span of the
-- driver's own, named @name@, whose parent is the trace context
-- @traceparent@ states, and in no span the driver had open.
continued :: Text -> Text -> IO a -> IO a
continued traceparent name action = bracket (attachContext Context.empty) detachContext $ \_ ->
  Telemetry.inTrace (Just (TraceCarrier {traceCarrierTraceparent = traceparent, traceCarrierTracestate = Nothing})) $
    inDriverSpan name action

-- | Run @action@ in a span of the driver's own, named @name@, a child of the
-- span it is in.
inDriverSpan :: Text -> IO a -> IO a
inDriverSpan name action = do
  tracer <- driverTracer
  Trace.inSpan'' tracer name Trace.defaultSpanArguments (const action)

-- | The driver's own tracer, through the installed provider.
driverTracer :: IO TraceCore.Tracer
driverTracer = do
  provider <- Trace.getGlobalTracerProvider
  Trace.getTracer provider (TraceCore.instrumentationLibrary "xynolog-conformance" "1") Trace.tracerOptions

-- | Report what the claims hand out, until the claiming ends.
reportClaims :: Driver -> Worker.Claims -> IO ()
reportClaims driver handed = do
  more <- Worker.next handed (either refused (\some -> Worker.withHeldJob some (runJob some)))
  forM_ more (const (reportClaims driver handed))
  where
    refused refusal =
      say driver . ConformanceDriverLineRefused . MkConformanceDriverLineRefused $
        ConformanceFailure
          { conformanceFailureCode = Code.busRequestCode <$> claimRefusalCode refusal,
            conformanceFailureDetail = claimRefusalMessage refusal,
            conformanceFailureFailureClass = Nothing,
            conformanceFailureStatus = Nothing
          }
    -- A span of the driver's own for the job, as a worker's code runs it, until its attempt is over.
    runJob :: Worker.SomeHeldJob -> Worker.HeldJob result -> IO ()
    runJob some job =
      Telemetry.inTrace (Just (Worker.trace job)) $ do
        tracer <- driverTracer
        Trace.inSpan''
          tracer
          ("job:" <> jobTypeText (Worker.jobType job))
          Trace.defaultSpanArguments {Trace.attributes = HashMap.singleton "job.id" (toAttribute (jobIdValue (Worker.jobId job)))}
          $ \_ -> do
            busy <- newTVarIO False
            held <- (\context -> ActiveJob some context busy) <$> getContext
            atomically (writeTVar (currentJob driver) (Just held))
            say driver (ConformanceDriverLineClaimed (MkConformanceDriverLineClaimed (heldJobOf job)))
            withAsync (signals job) $ \_ ->
              atomically ((&&) <$> Worker.settled job <*> (not <$> readTVar busy) >>= check)
            atomically (writeTVar (currentJob driver) Nothing)
    signals :: Worker.HeldJob result -> IO ()
    signals job = do
      atomically (Worker.cancelled job >>= check)
      say driver (ConformanceDriverLineSignalled (MkConformanceDriverLineSignalled (jobIdValue (Worker.jobId job))))

claim :: Driver -> Object -> IO Value
claim driver args = do
  before <- readTVarIO (claims driver)
  when (isJust before) (throwIO (Misuse "The worker is already claiming"))
  client <- readTVarIO (workersClient driver) >>= maybe (throwIO (Misuse "No client is open")) pure
  accepts <- optional args "accepts"
  worker <- case accepts of
    Nothing -> theWorker driver
    Just filters -> do
      worker <- optional args "engine" >>= \engine -> optional args "limits" >>= Worker.newWorker filters engine
      worker <$ atomically (writeTVar (made driver) (Just worker))
  waits <- readTVarIO (claimWaits driver)
  handed <- Job.claim (Client.job client) worker (Just waits)
  atomically (writeTVar (claims driver) (Just handed))
  reporter driver $ \ready -> Worker.stalled handed $ \events ->
    ready >> Stream.mapM_ (say driver . ConformanceDriverLineStalled . MkConformanceDriverLineStalled . jobIdValue . heldJobStallJobId) events
  reporter driver $ \ready -> ready >> reportClaims driver handed
  pure Null

theWorker :: Driver -> IO Worker.Worker
theWorker driver = readTVarIO (made driver) >>= maybe (throwIO (Misuse "No worker was made")) pure

-- | What of an operation's arguments is the value it hands the worker, and
-- none of the driver protocol's own.
stating :: (FromJSON value) => Object -> IO value
stating args = decode (Object (foldr KM.delete args ["id", "op", "continuing", "instrument", "error"]))

workerPerform :: Driver -> Integer -> Text -> Object -> Maybe (IO Value)
workerPerform driver identifier operation args = case operation of
  "close" -> Just $ do
    readTVarIO (claims driver) >>= mapM_ Worker.stop
    _ <- opened driver
    Null <$ leave driver
  "claim" -> Just $ claim driver args
  "limits" -> Just $ do
    worker <- theWorker driver
    Null <$ (need args "limits" >>= Worker.setLimits worker)
  "progress" -> Just $ onJob driver args $ \job -> Null <$ (stating args >>= Worker.progress job)
  "checkpoint" -> Just $ onJob driver args $ \job -> Null <$ (stating args >>= Worker.checkpoint job)
  "commit" -> Just $ onJob driver args $ \job -> do
    resource <- need args "resourceId"
    annotations <- need args "annotations"
    Null <$ (optional args "instrument" >>= Worker.commit job resource annotations)
  -- A completion is its verb's, so the verb is matched before the result is read.
  "complete" -> Just $ do
    instrument <- optional args "instrument"
    ending driver args $ \some -> case some of
      Worker.HeldMark job -> need args "result" >>= \result -> Worker.complete job result instrument
      Worker.HeldYield job -> need args "result" >>= \result -> Worker.complete job result instrument
  "fail" -> Just $ do
    message <- need args "error"
    failed <- stating args
    instrument <- optional args "instrument"
    ending driver args (\some -> Worker.withHeldJob some (\job -> Worker.fail job message (Just failed) instrument))
  "release" -> Just $ do
    reached <- stating args
    instrument <- optional args "instrument"
    ending driver args (\some -> Worker.withHeldJob some (\job -> Worker.release job (Just reached) instrument))
  "vitals" -> Just $ readTVarIO (claims driver) >>= maybe (throwIO (Misuse "The worker is not claiming")) (fmap toJSON . Worker.vitals)
  _ -> perform driver identifier operation args

answer :: Driver -> Integer -> IO Value -> IO ()
answer driver identifier action = do
  outcome <- try action
  case answerValue identifier outcome of
    Right value -> say driver value
    Left problem -> atomically (void (tryPutTMVar (fatal driver) problem))

dispatch :: Driver -> Object -> IO ()
dispatch driver args = do
  identifier <- need args "id"
  operation <- need args "op"
  if operation == "abandon"
    then answer driver identifier $ do
      target <- need args "request"
      active <- readTVarIO (jobs driver)
      maybe (throwIO (Misuse "No active operation to abandon")) cancel (Map.lookup target active)
      pure Null
    else case (if workerMode driver then workerPerform driver identifier operation args else perform driver identifier operation args) of
      Nothing -> say driver (unsupportedLine identifier)
      Just action ->
        -- A worker that stops waits for what the queue answers, and is asked other things meanwhile.
        if operation `elem` (["close" | not (workerMode driver)] ++ ["open", "set-token", "listen", "subscribe-resource", "release-resource", "sync"])
          then answer driver identifier action
          else mask $ \restore -> do
            go <- newEmptyMVar
            worker <-
              async $
                (takeMVar go >> restore (answer driver identifier action))
                  `finally` atomically (modifyTVar' (jobs driver) (Map.delete identifier))
            ( atomically $ do
                active <- readTVar (jobs driver)
                when (Map.member identifier active) (throwSTM (Misuse "Operation id is already active"))
                writeTVar (jobs driver) (Map.insert identifier worker active)
              )
              `onException` cancel worker
            putMVar go ()

-- | A frame's line: the frame as it was delivered, and the trace it was
-- delivered in, when it was delivered in one.
frameLine :: Transport.Frame -> ConformanceDriverLine
frameLine delivered =
  ConformanceDriverLineFrame
    ( MkConformanceDriverLineFrame
        (ConformanceDriverLineFrameFrame {conformanceDriverLineFrameFrameChannel = (busFrameChannel frame), conformanceDriverLineFrameFrameCorrelationId = (busFrameCorrelationId frame), conformanceDriverLineFrameFramePayload = (Just (toJSON (busFramePayload frame))), conformanceDriverLineFrameFrameScope = (busFrameScope frame), conformanceDriverLineFrameFrameTrace = (Transport.frameTrace delivered)})
    )
  where
    frame = Transport.wireFrame delivered

serve :: Driver -> IO ()
serve driver = do
  say driver readyLine
  let loop = do
        ended <- hIsEOF stdin
        unless ended $ do
          line <- Char8.hGetLine stdin
          fields <- either (throwIO . Misuse) decode (readJson line)
          dispatch driver fields
          loop
  loop

dispose :: Driver -> IO ()
dispose driver = do
  leave driver
  readTVarIO (jobs driver) >>= mapM_ cancel
  readTVarIO (reporters driver) >>= mapM_ cancel

main :: IO ()
main = do
  endpoint <- lookupEnv "OTEL_EXPORTER_OTLP_ENDPOINT"
  case endpoint of
    Nothing -> run
    Just _ -> bracket Trace.initializeGlobalTracerProvider (\provider -> void (Trace.shutdownTracerProvider provider Nothing)) $ \_ ->
      bracket Metric.initializeGlobalMeterProvider (\provider -> void (Metric.shutdownMeterProvider provider Nothing)) (const run)

run :: IO ()
run = do
  arguments <- getArgs
  mode <- case arguments of [] -> pure False; ["--worker"] -> pure True; _ -> throwIO (Misuse "Unknown driver arguments")
  hSetBuffering stdout NoBuffering
  client <- Http.newHttpClient noProxy defaultManagerSettings
  temporary <- getTemporaryDirectory
  held <- (\unique -> temporary </> ("xynolog-haskell-wire-driver-" ++ UUID.toString unique)) <$> UUID.nextRandom
  -- The driver's own directory, which every file an upload holds is kept in, goes with the driver.
  bracket_ (createDirectory held) (removeDirectoryRecursive held) $ do
    driver <-
      Driver
        <$> newTVarIO Nothing
        <*> newTVarIO Nothing
        <*> newTVarIO Map.empty
        <*> newTVarIO []
        <*> newTVarIO Map.empty
        <*> newMVar ()
        <*> newEmptyTMVarIO
        <*> pure client
        <*> pure (Retry.RetryOptions now waitUntil (randomRIO (0, 1)))
        <*> newTVarIO Nothing
        <*> pure mode
        <*> newTVarIO Nothing
        <*> newTVarIO Nothing
        <*> newTVarIO Nothing
        <*> newTVarIO Nothing
        <*> newTVarIO (ClaimOptions Nothing Nothing Nothing Nothing Nothing)
        <*> pure held
    void (race (serve driver) (atomically (readTMVar (fatal driver)) >>= throwIO)) `finally` dispose driver
