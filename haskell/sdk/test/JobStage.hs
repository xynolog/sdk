{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | The dispatcher and the record a test stands in for, and a client of theirs
-- over a transport the test answers, on a clock the test moves.
--
-- What a claim is offered is held by the worker that claimed it until its end
-- is said, and each list of a client's workers is answered with what is held.
-- The record acknowledges every commit a test gives it no failure to answer
-- with. Whether an answer arrives is the wire's: one that is lost is one nobody
-- got.
module JobStage
  ( Stage (..),
    Sent (..),
    Meets (..),
    withStage,
    withStageAt,
    withStageTimed,
    workersChannels,
    offer,
    offerReply,
    holdNow,
    refuse,
    script,
    scriptUnreadable,
    arrivesIn,
    announce,
    relay,
    refuseAnnouncement,
    reopen,
    drops,
    opens,
    sentSoFar,
    sentOn,
    payloadsOn,
    tracesOn,
    awaitSent,
    channelsSent,
    quiet,
    pass,
    passing,
    settled,
    given,
    held,
    refused,
    namedCases,
    require,
    equal,
    decoded,
    look,
    with,
    within,
    without,
    codeOf,
    nobodyConnected,
    running,
    waiting,
    ended,
    highlighting,
    tagging,
    annotated,
    described,
    gathered,
    generation,
    noContent,
  )
where

import Control.Concurrent.Async (waitSTM)
import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, catch, displayException, throwIO)
import Control.Monad (forM, forM_, unless, void, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Key, Result (..), ToJSON, Value (..), fromJSON, object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (Pair)
import Data.List (partition)
import Data.Map.Strict qualified as Map
import Data.Maybe (isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (getContext)
import OpenTelemetry.Trace.Core qualified as Trace
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Claims (jobClaimChannels, jobCommitChannels)
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (TransportError (..), requestFailureOf)
import Xynolog.Internal.Lifetime (Lifetime)
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.Telemetry (activeTrace)
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Transport.Facts (traceField)
import Xynolog.Types
import Xynolog.Worker qualified as Worker

-- | A frame a client sent, the trace it was sent in, and the span.
data Sent = Sent {sentFrame :: BusFrame, sentIn :: Maybe TraceCarrier, sentSpan :: Maybe Trace.SpanContext}

-- | What befalls the answer to a request.
data Meets
  = Answered
  | Lost
  | -- | It arrives so many milliseconds later.
    AnsweredAfter Integer

data Stage = Stage
  { client :: Client.Client,
    input :: Transport.TransportInput,
    clock :: Time.ControlledTime,
    -- | The last sent is first.
    sent :: TVar [Sent],
    -- | What the next claims are answered with.
    offered :: TVar [Value],
    -- | The jobs that run.
    holding :: TVar [Value],
    -- | How each attempt's end was answered, by its job's id.
    over :: TVar (Map.Map Text Value),
    -- | The failures the next requests of an operation are answered with.
    refusals :: TVar (Map.Map Text [Value]),
    -- | What the next requests of an operation are answered with, where a test
    -- says so: 'Nothing' is an answer that cannot be read.
    scripted :: TVar (Map.Map Text [Maybe Value]),
    -- | The traces the next answers to an operation arrive in.
    arrivals :: TVar (Map.Map Text [TraceCarrier]),
    tasks :: Lifetime
  }

-- | Runs each case by its name, and fails with each that failed. One that waits
-- on what nothing can give fails.
namedCases :: String -> [(String, IO ())] -> IO ()
namedCases family named = do
  failures <- fmap concat . forM named $ \(name, action) ->
    ([] <$ Time.failingIfHung name action) `catch` \(problem :: SomeException) -> pure ["\n  " ++ name ++ ": " ++ displayException problem]
  unless (null failures) (ioError (userError (family ++ ":" ++ concat failures)))
  putStrLn ("PASS " ++ family ++ ": " ++ show (length named) ++ " cases")

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

equal :: (Eq value, Show value) => String -> value -> value -> IO ()
equal label actual expected =
  unless (actual == expected) (ioError (userError (label ++ ": expected " ++ show expected ++ ", got " ++ show actual)))

decoded :: (FromJSON value) => Value -> IO value
decoded value = case fromJSON value of
  Error problem -> ioError (userError (problem ++ " in " ++ show value))
  Success read' -> pure read'

-- | The member at a path of an object, if it has one.
look :: [Key] -> Value -> Maybe Value
look path value = case (path, value) of
  ([], found) -> Just found
  (key : rest, Object fields) -> KM.lookup key fields >>= look rest
  _ -> Nothing

-- | An object with these members, in place of its own.
with :: [Pair] -> Value -> Value
with more (Object fields) = Object (KM.fromList more <> fields)
with _ other = other

-- | An object with the member named changed, where it has it.
within :: Key -> (Value -> Value) -> Value -> Value
within key change (Object fields) = Object (maybe fields (\member -> KM.insert key (change member) fields) (KM.lookup key fields))
within _ _ other = other

without :: Key -> Value -> Value
without key (Object fields) = Object (KM.delete key fields)
without _ other = other

codeOf :: SomeException -> Maybe Text
codeOf problem = requestFailureCode <$> requestFailureOf problem

-- | What the gateway says while nobody who answers an operation is connected.
nobodyConnected :: Value
nobodyConnected = object ["message" .= ("nobody answers it" :: Text), "code" .= ("peer-unavailable" :: Text)]

-- | What a worker's stream names: the channels it claims by and those it
-- commits by.
workersChannels :: [Text]
workersChannels = jobClaimChannels ++ jobCommitChannels

-- | A client of every channel, on a clock of its own, and what befalls the
-- answer to each of its requests, in order. Those after them are answered.
withStage :: [Meets] -> (Stage -> IO result) -> IO result
withStage schedule use = Time.newTime >>= \time -> withStageAt time Channel.channelNames schedule use

-- | A client of the channels named, on a clock.
withStageAt :: Time.ControlledTime -> [Text] -> [Meets] -> (Stage -> IO result) -> IO result
withStageAt = withStageTimed Settings.protocolClientTiming

-- | A client that keeps these waits.
withStageTimed :: Settings.ClientTiming -> Time.ControlledTime -> [Text] -> [Meets] -> (Stage -> IO result) -> IO result
withStageTimed timing time channels schedule use =
  bracket (Lifetime.newLifetime "the test is over") Lifetime.close $ \running' -> do
    cell <- newEmptyTMVarIO
    ids <- newTVarIO (0 :: Integer)
    meets <- newTVarIO schedule
    let options = Bus.BusOptions (Time.now time) (Time.waitUntil time) (atomically (modifyTVar' ids (+ 1) >> Text.pack . show <$> readTVar ids))
        send frame = do
          stage <- atomically (readTMVar cell)
          under <- activeTrace
          active <- Context.lookupSpan <$> getContext >>= traverse Trace.getSpanContext
          atomically (modifyTVar' (sent stage) (Sent frame under active :))
          void (answering stage meets frame)
          pure Nothing
    bracket (Transport.newTransport (Transport.TransportOptions "local://stage" (Set.fromList channels) send (pure ()))) (Transport.dispose . fst) $ \(carrier, source) -> do
      Transport.setState source Transport.ConnectionStateConnecting
      Transport.setState source Transport.ConnectionStateOpen
      bracket (Client.newClient carrier noContent Nothing options timing Settings.protocolTransportTiming Nothing) Client.dispose $ \owned -> do
        stage <-
          Stage owned source time
            <$> newTVarIO []
            <*> newTVarIO []
            <*> newTVarIO []
            <*> newTVarIO Map.empty
            <*> newTVarIO Map.empty
            <*> newTVarIO Map.empty
            <*> newTVarIO Map.empty
            <*> pure running'
        atomically (putTMVar cell stage)
        use stage

noContent :: Content.ContentTransport
noContent =
  Content.ContentTransport
    (\_ _ -> none)
    (\_ _ _ -> none)
    (\_ _ _ -> none)
    (\_ _ _ _ -> none)
    (\_ _ -> none)
    (\_ _ -> none)
    (\_ _ _ -> none)
    (const none)
    (const none)
    (const none)
    (const none)
    (\_ _ -> none)
    (pure ())
  where
    none = ioError (userError "nothing here answers for content")

-- | Answers a frame that is a request, as the schedule has its answer arrive.
answering :: Stage -> TVar [Meets] -> BusFrame -> IO ()
answering stage meets frame =
  forM_ [operation | operation@(Channel.SomeOperation one) <- Channel.allOperations, let { (request, _, _) = Channel.operationChannels one }, Channel.channelName request == name] $ \(Channel.SomeOperation operation) -> do
    let (_, success, failure) = Channel.operationChannels operation
        named = KM.filterWithKey (\key _ -> Key.toText key `elem` Channel.operationReplyNames operation) asked
        arrives channel arrivedIn fields = Transport.receive (input stage) (BusFrame channel (busFrameCorrelationId frame) (BusFramePayload (fields <> maybe KM.empty (KM.singleton (Key.fromText traceField) . toJSON) arrivedIn)) Nothing)
    (met, arrivedIn, answer) <- atomically $ do
      planned <- readTVar meets
      met <- case planned of
        [] -> pure Answered
        first : rest -> first <$ writeTVar meets rest
      (,,) met <$> popped name (arrivals stage) <*> answerTo stage name asked
    let deliver = case answer of
          Left (Object reason) -> arrives (Channel.channelName failure) arrivedIn reason
          Left other -> ioError (userError ("a failure is no object: " ++ show other))
          Right response -> arrives (Channel.channelName success) arrivedIn (named <> maybe KM.empty (KM.singleton "response") response)
    case met of
      Answered -> deliver
      Lost -> pure ()
      AnsweredAfter ms -> do
        due <- (+ ms * 1000000) <$> Time.now (clock stage)
        void (Lifetime.start (tasks stage) (Time.waitUntil (clock stage) due >> deliver))
  where
    name = busFrameChannel frame
    asked = busFramePayloadAdditionalProperties (busFramePayload frame)

-- | What an operation's next request is answered with: a failure, or its
-- response.
answerTo :: Stage -> Text -> KM.KeyMap Value -> STM (Either Value (Maybe Value))
answerTo stage name asked = do
  refusal <- popped name (refusals stage)
  case refusal of
    Just reason -> pure (Left reason)
    Nothing -> popped name (scripted stage) >>= maybe (peers stage name asked) (pure . Right)

-- | The next of what is planned for an operation, which is planned no more.
popped :: Text -> TVar (Map.Map Text [item]) -> STM (Maybe item)
popped name cell = do
  planned <- readTVar cell
  case Map.lookup name planned of
    Just (first : rest) -> Just first <$ writeTVar cell (Map.insert name rest planned)
    _ -> pure Nothing

peers :: Stage -> Text -> KM.KeyMap Value -> STM (Either Value (Maybe Value))
peers stage name asked = case name of
  "job:register-workers" -> do
    jobs <- readTVar (holding stage)
    answered (object ["held" .= [Object (KM.fromList [(key, value) | (key, Just value) <- [("jobId", look ["metadata", "id"] job), ("worker", look ["worker"] job), ("attempt", look ["attempt"] job)]]) | job <- jobs]])
  "job:claim" -> do
    waits <- readTVar (offered stage)
    case waits of
      [] -> pure (Left (object ["message" .= ("No pending job matches" :: Text), "code" .= ("none-pending" :: Text)]))
      first : rest -> do
        writeTVar (offered stage) rest
        let handed = within "job" (with [("worker", worker) | Just worker <- [KM.lookup "worker" asked]]) first
        forM_ (look ["job"] handed) $ \job ->
          modifyTVar' (holding stage) (\jobs -> filter ((/= look ["metadata", "id"] job) . look ["metadata", "id"]) jobs ++ [job])
        answered handed
  "job:settle" -> do
    jobs <- readTVar (holding stage)
    let (its, others) = partition isIts jobs
    forM_ (take 1 its) $ \job -> do
      writeTVar (holding stage) others
      modifyTVar' (over stage) (Map.insert identity (object ["accepted" .= True, "job" .= ended job (Object asked)]))
    -- An end that was answered already is answered alike.
    Map.lookup identity <$> readTVar (over stage) >>= maybe unscripted answered
  "job:status-requested" -> filter isIts <$> readTVar (holding stage) >>= maybe unscripted answered . first'
  "mark:commit" -> do
    let ids = [value | Just (Array annotations) <- [KM.lookup "annotations" asked], Just value <- map (look ["id"]) (foldr (:) [] annotations)]
    answered (object ["persisted" .= length ids, "annotationIds" .= ids])
  _ -> unscripted
  where
    answered = pure . Right . Just
    unscripted = throwSTM (TransportError Code.TransportError ("nothing is scripted to answer " <> name) Nothing Nothing)
    identity = maybe "" text (KM.lookup "jobId" asked)
    isIts job = look ["metadata", "id"] job == KM.lookup "jobId" asked
    first' values = case values of value : _ -> Just value; [] -> Nothing
    text value = case value of String said -> said; other -> Text.pack (show other)

-- | A job as the queue has it once its attempt has an end.
ended :: Value -> Value -> Value
ended job end = with reported . within "metadata" later $ case (look ["outcome"] end, look ["cancelRequested"] job) of
  (Just (String "completed"), _) -> over' "complete" (without "cancelRequested" its)
  (Just (String "failed"), _) -> over' "failed" (without "cancelRequested" its)
  (_, Just _) -> over' "cancelled" its
  _ ->
    with
      [ "status" .= ("pending" :: Text),
        "lastAttempt" .= with [(key, value) | key <- ["attempt", "holder"], Just value <- [look [key] job]] (object ["endedAt" .= at])
      ]
      (foldr without its ["attempt", "holder", "startedAt", "progress"])
  where
    at = "2026-01-01T00:00:09.000Z" :: Text
    its = foldr without job ["heardAt", "worker"]
    over' :: Text -> Value -> Value
    over' status = with ["status" .= status, "completedAt" .= at]
    later metadata = case look ["revision"] metadata of
      Just (Number revision) -> with ["revision" .= (revision + 1)] metadata
      _ -> metadata
    reported = [(key, value) | key <- ["result", "error", "failureClass"], Just value <- [look [key] end]]

-- | The next claim is answered with a job.
offer :: Stage -> Value -> IO ()
offer stage job = offerReply stage (object ["job" .= job])

offerReply :: Stage -> Value -> IO ()
offerReply stage reply = atomically (modifyTVar' (offered stage) (++ [reply]))

-- | These jobs run, and no other.
holdNow :: Stage -> [Value] -> IO ()
holdNow stage = atomically . writeTVar (holding stage)

-- | The next requests of an operation are answered with these failures.
refuse :: Stage -> Text -> [Value] -> IO ()
refuse stage name reasons = atomically (modifyTVar' (refusals stage) (Map.insertWith (flip (++)) name reasons))

-- | The next requests of an operation are answered with these responses.
script :: Stage -> Text -> [Value] -> IO ()
script stage name responses = atomically (modifyTVar' (scripted stage) (Map.insertWith (flip (++)) name (map Just responses)))

-- | The next so many requests of an operation are answered with what cannot be
-- read.
scriptUnreadable :: Stage -> Text -> Int -> IO ()
scriptUnreadable stage name times = atomically (modifyTVar' (scripted stage) (Map.insertWith (flip (++)) name (replicate times Nothing)))

-- | The next answers to an operation arrive in these traces.
arrivesIn :: Stage -> Text -> [TraceCarrier] -> IO ()
arrivesIn stage name traces = atomically (modifyTVar' (arrivals stage) (Map.insertWith (flip (++)) name traces))

-- | The queue says how a job stands, to everyone.
announce :: Stage -> Value -> IO ()
announce stage job = relay stage (object ([("jobId", identity) | Just identity <- [look ["metadata", "id"] job]] ++ ["job" .= job]))

relay :: Stage -> Value -> IO ()
relay stage said = case said of
  Object fields -> Transport.receive (input stage) (BusFrame (Channel.channelName Channel.JobAnnounce) Nothing (BusFramePayload fields) Nothing)
  other -> ioError (userError ("an announcement is no object: " ++ show other))

-- | What the transport delivers in place of an announcement it could not read:
-- one whose payload is no object.
refuseAnnouncement :: Stage -> IO ()
refuseAnnouncement stage =
  Transport.receiveRefusal
    (input stage)
    FrameRefusal
      { frameRefusalChannel = Channel.channelName Channel.JobAnnounce,
        frameRefusalMember = "payload",
        frameRefusalReason = FrameRefusalReasonMalformed,
        frameRefusalPayload = Just (String "job-8"),
        frameRefusalScope = Nothing,
        frameRefusalCorrelationId = Nothing
      }

drops :: Stage -> IO ()
drops stage = Transport.setState (input stage) Transport.ConnectionStateReconnecting

-- | The stream opens again after a drop.
opens :: Stage -> IO ()
opens stage = mapM_ (Transport.setState (input stage)) [Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen]

-- | A drop of the stream that is over at once.
reopen :: Stage -> IO ()
reopen stage = drops stage >> opens stage

sentSoFar :: Stage -> IO [Sent]
sentSoFar stage = reverse <$> readTVarIO (sent stage)

sentOn :: Stage -> Text -> IO [Sent]
sentOn stage name = filter ((== name) . busFrameChannel . sentFrame) <$> sentSoFar stage

payloadOf :: Sent -> Value
payloadOf = Object . busFramePayloadAdditionalProperties . busFramePayload . sentFrame

-- | The payload of each frame sent on a channel, in order.
payloadsOn :: Stage -> Text -> IO [Value]
payloadsOn stage name = map payloadOf <$> sentOn stage name

-- | The trace of each frame sent on a channel, in order: none for one sent in
-- none.
tracesOn :: Stage -> Text -> IO [Maybe TraceCarrier]
tracesOn stage name = map sentIn <$> sentOn stage name

-- | Waits until so many frames were sent on a channel, and until nothing more
-- is about to happen. The payload of each.
awaitSent :: Stage -> Text -> Int -> IO [Value]
awaitSent stage name count = do
  atomically (readTVar (sent stage) >>= check . (>= count) . length . filter ((== name) . busFrameChannel . sentFrame))
  Time.settle
  payloadsOn stage name

-- | The channel of each frame sent, in order.
channelsSent :: Stage -> IO [Text]
channelsSent stage = map (busFrameChannel . sentFrame) <$> sentSoFar stage

-- | Nothing more happens before the clock moves.
quiet :: IO ()
quiet = Time.settle

-- | The clock moves on by so many milliseconds.
pass :: Stage -> Integer -> IO ()
pass stage ms = Time.advance (clock stage) (ms * 1000000)

-- | The clock moves on to an instant so many milliseconds from now, that
-- something waits for.
passing :: Stage -> Integer -> IO ()
passing stage ms = do
  from <- Time.now (clock stage)
  Time.awaitDue (clock stage) (from + ms * 1000000)
  pass stage ms

-- | What a worker's claims hand over next, read in a thread of its own. The
-- thread has a job it is handed until the attempt was given its end.
given :: Stage -> Worker.Claims -> IO (IO (Maybe (Either ClaimRefusal Worker.SomeHeldJob)))
given stage claims = do
  handed <- newEmptyTMVarIO
  reader <- Lifetime.start (tasks stage) $ do
    whether <- Worker.next claims $ \what -> do
      atomically (putTMVar handed (Just what))
      either (const (pure ())) settled what
    when (isNothing whether) (atomically (putTMVar handed Nothing))
  pure (atomically (readTMVar handed `orElse` (waitSTM reader >> retry)))

-- | Waits until a held job was given its end.
settled :: Worker.SomeHeldJob -> IO ()
settled job = atomically (Worker.withHeldJob job Worker.settled >>= check)

-- | The job a worker's claims hand over next.
held :: Stage -> Worker.Claims -> IO Worker.SomeHeldJob
held stage claims = do
  handed <- given stage claims >>= id
  case handed of
    Just (Right job) -> pure job
    Just (Left refusal) -> ioError (userError ("the claim was refused: " ++ show refusal))
    Nothing -> ioError (userError "the claiming has ended")

-- | The refusal a worker's claims hand over next.
refused :: Stage -> Worker.Claims -> IO ClaimRefusal
refused stage claims = do
  handed <- given stage claims >>= id
  case handed of
    Just (Left refusal) -> pure refusal
    Just (Right job) -> throwIO (userError (show (Worker.withHeldJob job Worker.jobId) ++ " was handed over"))
    Nothing -> ioError (userError "the claiming has ended")

-- | A job somebody holds, in its first attempt, as the queue has it: its id,
-- its type, and more of its metadata and of its params.
running :: Text -> Text -> [Pair] -> Value -> Value
running identity kind metadata params =
  object
    [ "status" .= ("running" :: Text),
      "metadata"
        .= with
          metadata
          ( object
              [ "id" .= identity,
                "type" .= kind,
                "userId" .= ("did:web:kb.example:users:u" :: Text),
                "created" .= ("2026-01-01T00:00:00.000Z" :: Text),
                "revision" .= (2 :: Integer),
                "retryCount" .= (0 :: Integer),
                "maxRetries" .= (1 :: Integer)
              ]
          ),
      "params" .= with [("resourceId", String "res-1")] params,
      "attempt" .= (1 :: Integer),
      "holder" .= ("did:web:kb.example:users:w" :: Text),
      "startedAt" .= ("2026-01-01T00:00:01.000Z" :: Text),
      "progress" .= object [],
      "heardAt" .= ("2026-01-01T00:00:01.000Z" :: Text)
    ]

-- | A mark job that waits for somebody. It states less than the spec has a
-- tagging job state, on purpose: an announcement is compared with what a worker
-- takes as it came, so one this SDK could not type still wakes a worker that
-- takes it.
waiting :: Text -> Value
waiting motivation =
  object
    [ "status" .= ("pending" :: Text),
      "metadata"
        .= object
          [ "id" .= ("job-announced" :: Text),
            "type" .= ("mark" :: Text),
            "userId" .= ("did:web:kb.example:users:u" :: Text),
            "created" .= ("2026-01-01T00:00:00.000Z" :: Text),
            "revision" .= (1 :: Integer),
            "retryCount" .= (0 :: Integer),
            "maxRetries" .= (1 :: Integer)
          ],
      "params" .= object ["resourceId" .= ("res-9" :: Text), "motivation" .= motivation]
    ]

-- | A highlighting job's params.
highlighting :: Value
highlighting = object ["motivation" .= ("highlighting" :: Text)]

-- | A tagging job's params, as the caller sent them.
tagging :: Value
tagging = object ["motivation" .= ("tagging" :: Text), "schemaId" .= ("legal-irac" :: Text), "categories" .= ["Issue" :: Text]]

-- | An annotation as the wire carries one: already made, with its id.
annotated :: Text -> Value
annotated identity =
  object
    [ "@context" .= ("http://www.w3.org/ns/anno.jsonld" :: Text),
      "type" .= ("Annotation" :: Text),
      "id" .= identity,
      "motivation" .= ("highlighting" :: Text),
      "target"
        .= object
          [ "source" .= ("res-1" :: Text),
            "selector" .= object ["type" .= ("TextQuoteSelector" :: Text), "exact" .= ("the words of " <> identity)]
          ],
      "created" .= ("2026-01-01T00:00:00.000Z" :: Text)
    ]

-- | A resource as the wire describes one.
described :: Text -> Value
described identity =
  object
    [ "@context" .= ("https://schema.org" :: Text),
      "@id" .= identity,
      "name" .= ("A resource" :: Text),
      "representations" .= [object ["mediaType" .= ("text/plain" :: Text), "checksum" .= ("9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08" :: Text), "rel" .= ("display" :: Text)]]
    ]

-- | A context gathered for a focus, as a yield job's params carry one.
gathered :: (ToJSON focus) => focus -> Value
gathered focus = object ["focus" .= toJSON focus, "graph" .= object ["nodes" .= ([] :: [Value]), "edges" .= ([] :: [Value])], "metadata" .= object []]

-- | The params of a yield job that makes a resource, without the context it is
-- made from, which stands beside the job.
generation :: Value
generation = object ["yields" .= ("resource" :: Text), "title" .= ("A summary" :: Text), "storageUri" .= ("file://summary.md" :: Text)]
