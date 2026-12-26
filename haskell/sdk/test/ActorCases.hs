{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module ActorCases (actorCases) where

import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, finally, fromException, throwIO)
import Control.Monad (forM_, unless, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), ToJSON, Value (..), fromJSON, object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (asum, toList)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import TableSamples (channelShape, flat, shapeMembers)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Delegation qualified as Delegation
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), RequestFailure (..), TransportError (..))
import Xynolog.Internal.Generated.TimingValues (timingValues)
import Xynolog.Internal.StateTasks qualified as Tasks
import Xynolog.Internal.Transport qualified as Local
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Retry (RetryOptions (..))
import Xynolog.State.Beckon qualified as Beckon
import Xynolog.State.Gather qualified as Gather
import Xynolog.State.Jobs qualified as Jobs
import Xynolog.State.Mark qualified as Mark
import Xynolog.State.Match qualified as Match
import Xynolog.State.Yield qualified as Yield
import Xynolog.StateValue qualified as State
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member key (Object fields) = maybe (error ("missing actor case member " ++ Text.unpack key)) id (KM.lookup (Key.fromText key) fields)
member _ _ = error "actor case member of nonobject"

decode :: (FromJSON result) => Value -> IO result
decode value = case fromJSON value of Error diagnostic -> ioError (userError diagnostic); Success result -> pure result

-- | The mark job of the id given, as the queue holds it running.
runningJob :: Value -> Value
runningJob identity =
  object
    [ "status" .= ("running" :: Text),
      "metadata"
        .= object
          [ "id" .= identity,
            "type" .= ("mark" :: Text),
            "userId" .= ("did:web:example.org:users:alice" :: Text),
            "created" .= ("2026-10-01T00:00:00.000Z" :: Text),
            "revision" .= (2 :: Integer),
            "retryCount" .= (0 :: Integer),
            "maxRetries" .= (1 :: Integer)
          ],
      "params" .= object ["resourceId" .= ("res-1" :: Text)],
      "startedAt" .= ("2026-10-01T00:00:01.000Z" :: Text),
      "progress" .= object []
    ]

objectFields :: Value -> KM.KeyMap Value
objectFields (Object fields) = fields
objectFields _ = error "actor case object expected"

-- | What a unit is made with that its kind needs.
needed :: Text -> Maybe Text -> IO Value
needed what = maybe (ioError (userError ("a unit is made with no " ++ Text.unpack what))) (pure . String)

-- | The value of the timing @name@.
timingNamed :: Text -> Rational
timingNamed name = case toJSON timingValues of
  Object timings | Just (Number value) <- KM.lookup (Key.fromText name) timings -> toRational value
  _ -> error ("no timing " ++ Text.unpack name)

-- | How long a step passes, in milliseconds.
duration :: ProtocolData.ClientStateUnitsPass -> Rational
duration (ProtocolData.ClientStateUnitsPassInteger milliseconds) = toRational milliseconds
duration (ProtocolData.ClientStateUnitsPassObject stated) =
  timingNamed (ProtocolData.clientStateUnitsObjectTiming stated) * maybe 1 toRational (ProtocolData.clientStateUnitsObjectTimes stated)
    + maybe 0 toRational (ProtocolData.clientStateUnitsObjectPlusMs stated)

-- | Whether a step acts, so the units are unsettled until a later step settles them.
acts :: ProtocolData.ClientStateUnitsStepsItem -> Bool
acts step = case step of
  ProtocolData.ClientStateUnitsStepsItemInvoke _ -> True
  ProtocolData.ClientStateUnitsStepsItemSay _ -> True
  ProtocolData.ClientStateUnitsStepsItemDeliver _ -> True
  ProtocolData.ClientStateUnitsStepsItemAnswer _ -> True
  ProtocolData.ClientStateUnitsStepsItemQueueReply _ -> True
  ProtocolData.ClientStateUnitsStepsItemDispose _ -> True
  ProtocolData.ClientStateUnitsStepsItemReopen _ -> True
  _ -> False

data Unit = Unit (Map.Map Text (STM Value)) (Map.Map Text (IO Bool)) (Text -> Value -> IO ()) (IO ())

property :: (ToJSON value) => Text -> State.StateValue value -> (Text, STM Value, IO Bool)
property name value = (name, toJSON <$> State.current value, ends value)

requestProperty :: Text -> State.StateValue (Maybe RequestFailure) -> (Text, STM Value, IO Bool)
requestProperty name value = (name, maybe Null requestValue <$> State.current value, ends value)

delegationProperty :: Text -> State.StateValue (Maybe Delegation.DelegationFailure) -> (Text, STM Value, IO Bool)
delegationProperty name value = (name, maybe Null delegationValue <$> State.current value, ends value)

-- | Reads what is observed to its end.
ends :: State.StateValue value -> IO Bool
ends value = State.watch value (fmap (const True) . Stream.toList_)

requestValue :: RequestFailure -> Value
requestValue (RequestFailureBusRequest failed) = requestCarried (RequestFailureCodeBusRequest (busRequestErrorCode failed)) (busRequestValue failed)
requestValue (RequestFailureTransport failed) = requestCarried (RequestFailureCodeTransport (transportErrorCode failed)) (transportValue failed)

-- Every kind of code Protocol's RequestFailureCode names is one a RequestFailure
-- arm carries: a kind Protocol adds leaves this match incomplete, which the
-- build's -Werror refuses until RequestFailure carries it too.
requestCarried :: RequestFailureCode -> Value -> Value
requestCarried (RequestFailureCodeBusRequest _) value = value
requestCarried (RequestFailureCodeTransport _) value = value

delegationValue :: Delegation.DelegationFailure -> Value
delegationValue (Delegation.DelegationFailureBusRequest failed) = delegationCarried (DelegationFailureCodeBusRequest (busRequestErrorCode failed)) (busRequestValue failed)
delegationValue (Delegation.DelegationFailureTransport failed) = delegationCarried (DelegationFailureCodeTransport (transportErrorCode failed)) (transportValue failed)
delegationValue (Delegation.DelegationFailureJob failed) = delegationCarried (DelegationFailureCodeJob (Delegation.jobErrorCode failed)) (jobValue failed)

-- The same of DelegationFailureCode and DelegationFailure.
delegationCarried :: DelegationFailureCode -> Value -> Value
delegationCarried (DelegationFailureCodeJob _) value = value
delegationCarried (DelegationFailureCodeBusRequest _) value = value
delegationCarried (DelegationFailureCodeTransport _) value = value

-- | The jobs as a case states them: with a failure only where there is one.
jobsValue :: JobsState -> Value
jobsValue held =
  object
    ( ["jobs" .= jobsStateJobs held, "isListed" .= jobsStateIsListed held]
        ++ ["failure" .= requestValue (requestFailure problem) | Just problem <- [jobsStateFailure held]]
    )

requestFailure :: SomeException -> RequestFailure
requestFailure problem =
  fromMaybe
    (error ("a listing failed as no request does: " ++ show problem))
    (asum [RequestFailureBusRequest <$> fromException problem, RequestFailureTransport <$> fromException problem])

-- | An error observed, marked as one wherever it sits: a case states only some
-- of its members.
errorValue :: [(Key.Key, Value)] -> Value
errorValue members = object [("$error", object members)]

busRequestValue :: BusRequestError -> Value
busRequestValue failed = errorValue ["code" .= Code.busRequestCode (busRequestErrorCode failed), "message" .= busRequestErrorMessage failed]

transportValue :: TransportError -> Value
transportValue failed = errorValue ["code" .= Code.transportCode (transportErrorCode failed), "message" .= transportErrorMessage failed]

jobValue :: Delegation.JobError -> Value
jobValue failed =
  errorValue ([("code", String (Code.jobCode (Delegation.jobErrorCode failed)))] ++ maybe [] (\message -> [("message", String message)]) (Delegation.jobErrorMessage failed))

unitOf :: [(Text, STM Value, IO Bool)] -> (Text -> Value -> IO ()) -> IO () -> Unit
unitOf properties invoke close = Unit (Map.fromList [(name, value) | (name, value, _) <- properties]) (Map.fromList [(name, end) | (name, _, end) <- properties]) invoke close

makeUnit :: Client.Client -> Time.ControlledTime -> Text -> ProtocolData.ClientStateUnitsMadeValue -> IO Unit
makeUnit client time kind inputs = case kind of
  "beckon" -> do
    unit <- needed "resourceId" (ProtocolData.clientStateUnitsMadeValueResourceId inputs) >>= decode >>= Beckon.newBeckonStateUnit client
    pure
      ( unitOf
          [property "hoveredAnnotationId" (Beckon.hoveredAnnotationId unit)]
          (\name args -> case name of "focus" -> decode (member "annotationId" args) >>= Beckon.focus unit; _ -> unknown)
          (Beckon.dispose unit)
      )
  "match" -> do
    unit <- Match.newMatchStateUnit client
    pure (unitOf [] (\_ _ -> unknown) (Match.dispose unit))
  "gather" -> do
    unit <- needed "resourceId" (ProtocolData.clientStateUnitsMadeValueResourceId inputs) >>= decode >>= Gather.newGatherStateUnit client
    pure
      ( unitOf
          [ property "context" (Gather.context unit),
            property "loading" (Gather.loading unit),
            requestProperty "error" (Gather.error unit),
            property "annotationId" (Gather.annotationId unit),
            property "resourceContext" (Gather.resourceContext unit),
            property "resourceLoading" (Gather.resourceLoading unit),
            requestProperty "resourceError" (Gather.resourceError unit)
          ]
          ( \name args -> case name of
              "gatherAnnotation" -> do
                identity <- decode (member "annotationId" args)
                options <- traverse decode (KM.lookup "options" (objectFields args))
                Gather.gatherAnnotation unit identity options
              "gatherResource" -> do
                identity <- decode (member "resourceId" args)
                options <- decode (Object (KM.delete "resourceId" (objectFields args)))
                Gather.gatherResource unit identity (Just options)
              _ -> unknown
          )
          (Gather.dispose unit)
      )
  "yield" -> do
    unit <- needed "locale" (ProtocolData.clientStateUnitsMadeValueLocale inputs) >>= decode >>= Yield.newYieldStateUnit client
    pure
      ( unitOf
          [property "isGenerating" (Yield.isGenerating unit), property "progress" (Yield.progress unit), property "outcome" (Yield.outcome unit), delegationProperty "failure" (Yield.failure unit), property "jobId" (Yield.jobId unit)]
          ( \name args -> case name of
              "generate" -> do params <- decode (member "params" args); deadline <- traverse decode (KM.lookup "stallDeadlineMs" (objectFields args)); Yield.generate unit params deadline
              "dismissProgress" -> atomically (Yield.dismissProgress unit)
              _ -> unknown
          )
          (Yield.dispose unit)
      )
  "mark" -> do
    identity <- needed "resourceId" (ProtocolData.clientStateUnitsMadeValueResourceId inputs) >>= decode
    unit <- Mark.newMarkStateUnit client identity (RetryOptions (Time.now time) (Time.waitUntil time) (pure 0))
    pure
      ( unitOf
          [ property "pendingAnnotation" (Mark.pendingAnnotation unit),
            property "delegatingMotivation" (Mark.delegatingMotivation unit),
            property "progress" (Mark.progress unit),
            property "progressMotivation" (Mark.progressMotivation unit),
            delegationProperty "failure" (Mark.failure unit),
            property "jobId" (Mark.jobId unit)
          ]
          ( \name args -> case name of
              "requestDelegate" -> decode (member "params" args) >>= Mark.requestDelegate unit
              "cancelPending" -> atomically (Mark.cancelPending unit)
              "dismissProgress" -> atomically (Mark.dismissProgress unit)
              _ -> unknown
          )
          (Mark.dispose unit)
      )
  "jobs" -> do
    unit <- traverse (decode . String) (ProtocolData.clientStateUnitsMadeValueResourceId inputs) >>= Jobs.newJobsStateUnit client
    pure (unitOf [("state", jobsValue <$> State.current (Jobs.state unit), ends (Jobs.state unit))] (\_ _ -> unknown) (Jobs.dispose unit))
  _ -> unknown
  where
    unknown :: IO result
    unknown = ioError (userError "unknown shared actor action or unit")

expand :: KM.KeyMap Value -> Value -> Value
expand fixtures value = case value of
  Object fields | Just (String name) <- KM.lookup "$fixture" fields -> maybe (error "unknown actor fixture") (expand fixtures) (KM.lookup (Key.fromText name) fixtures)
  Object fields -> Object (fmap (expand fixtures) fields)
  Array items -> Array (fmap (expand fixtures) items)
  _ -> value

matches :: Value -> Value -> Bool
matches stated (Object actual) | Just observed <- KM.lookup "$error" actual = subset stated observed
matches (Object fields) actual | Just expected <- KM.lookup "$has" fields = subset expected actual
matches (Object expected) (Object actual) = KM.keys expected == KM.keys actual && all (\(key, value) -> maybe False (matches value) (KM.lookup key actual)) (KM.toList expected)
matches (Array expected) (Array actual) = length expected == length actual && and (zipWith matches (toList expected) (toList actual))
matches expected actual = expected == actual

subset :: Value -> Value -> Bool
subset (Object expected) (Object actual) = all (\(key, value) -> maybe False (matches value) (KM.lookup key actual)) (KM.toList expected)
subset expected actual = matches expected actual

data Rig = Rig Client.Client Transport.TransportInput (TVar [BusFrame]) (TVar (Map.Map Text [Value])) Tasks.Tasks

makeRig :: Time.ControlledTime -> (Value -> Value) -> ProtocolData.ClientStateUnitsTransport -> IO Rig
makeRig time expanded config = do
  sent <- newTVarIO []
  replies <-
    newTVarIO
      ( Map.fromList
          [ (Key.toText key, map expanded values)
          | (key, values) <- KM.toList (fromMaybe KM.empty (ProtocolData.clientStateUnitsTransportReplies config))
          ]
      )
  tasks <- Tasks.newTasks "state-unit test transport is closed"
  inputCell <- newEmptyTMVarIO
  serial <- newTVarIO (0 :: Integer)
  let clock = Bus.BusOptions (Time.now time) (Time.waitUntil time) (atomically $ do modifyTVar' serial (+ 1); Text.pack . show <$> readTVar serial)
      content = Content.ContentTransport (\_ _ -> unexpected) (\_ _ _ -> unexpected) (\_ _ _ _ -> unexpected) (\_ _ -> unexpected) (\_ _ -> unexpected) (\_ _ _ -> unexpected) (\_ -> unexpected) (\_ -> unexpected) (\_ -> unexpected) (\_ -> unexpected) (\_ _ -> unexpected) (pure ())
      send envelope = do
        atomically (modifyTVar' sent (++ [envelope]))
        queued <- atomically $ do
          allReplies <- readTVar replies
          let channel = busFrameChannel envelope
          case Map.findWithDefault [] channel allReplies of
            [] -> pure Nothing
            first : rest -> writeTVar replies (Map.insert channel rest allReplies) >> pure (Just first)
        let input = Object (busFramePayloadAdditionalProperties (busFramePayload envelope))
            channel = busFrameChannel envelope
            jobs = ProtocolData.clientStateUnitsTransportAnswers config == ProtocolData.ClientStateUnitsAnswersJobs
            auto
              | Just reply <- queued = Just reply
              | jobs && channel == Channel.channelName Channel.JobCreate = Just (object ["jobId" .= ("job-1" :: Text)])
              | jobs && channel == Channel.channelName Channel.JobStatusRequested = Just (runningJob (member "jobId" input))
              | otherwise = Nothing
        case auto of
          Nothing | ProtocolData.clientStateUnitsTransportAnswers config == ProtocolData.ClientStateUnitsAnswersNever -> pure ()
          Nothing -> throwIO (BusRequestError Code.BusRequestRejected "scripted refusal" Nothing)
          Just reply -> Tasks.fork tasks $ do
            let delay = fromMaybe 0 (ProtocolData.clientStateUnitsTransportDelayMs config)
            now <- Time.now time
            when (delay > 0) (Time.waitUntil time (now + delay * 1000000))
            inputPort <- atomically (readTMVar inputCell)
            deliverReply inputPort envelope reply
        pure (Just 1)
  (carrier, input) <- Transport.newTransport (Transport.TransportOptions "local://state-unit-cases" (Set.fromList Channel.channelNames) send (Tasks.dispose tasks))
  atomically (putTMVar inputCell input)
  Transport.setState input Transport.ConnectionStateConnecting
  Transport.setState input Transport.ConnectionStateOpen
  client <- Client.newClient carrier content Nothing clock Settings.protocolClientTiming Settings.protocolTransportTiming Nothing
  pure (Rig client input sent replies tasks)
  where
    unexpected :: IO result
    unexpected = ioError (userError "state-unit case unexpectedly used content transport")

-- The operation's success channel's shape in the Required table determines wrapping.
deliverReply :: Transport.TransportInput -> BusFrame -> Value -> IO ()
deliverReply input request value = case [Channel.SomeOperation operation | Channel.SomeOperation operation <- Channel.allOperations, let (channel, _, _) = Channel.operationChannels operation, Channel.channelName channel == busFrameChannel request] of
  [Channel.SomeOperation operation] -> do
    let (_, reply, _) = Channel.operationChannels operation
        wrapped = if any ((== "response") . fst) (shapeMembers (flat (channelShape (Channel.channelName reply)))) then Object (KM.singleton "response" value) else value
    Transport.receive input (BusFrame (Channel.channelName reply) (busFrameCorrelationId request) (BusFramePayload (objectFields wrapped)) Nothing)
  _ -> ioError (userError "state-unit reply has no generated operation")

actorCases :: FilePath -> IO ()
actorCases protocol = do
  table <- ProtocolData.clientStateUnits protocol
  let fixtures = objectFields (toJSON (ProtocolData.clientStateUnitsTableFixtures table))
      expanded = expand fixtures
      rows = [row | row <- ProtocolData.clientStateUnitsTableCases table, ProtocolData.clientStateUnitsCasesItemUnit row `elem` ["mark", "yield", "gather", "match", "beckon", "jobs"]]
  forM_ rows $ \row -> do
    let named = ProtocolData.clientStateUnitsCasesItemCase row
    result <- timeout 20000000 $ do
      time <- Time.newTime
      bracket (makeRig time expanded (ProtocolData.clientStateUnitsCasesItemTransport row)) (\(Rig client _ _ _ _) -> Client.dispose client) $ \(Rig client input sent queued tasks) -> do
        notes <- newTVarIO []
        settled <- newTVarIO False
        let channels = fromMaybe [] (ProtocolData.clientStateUnitsCasesItemListen row)
        detach <- Local.tapLocal (Client.bus client) $ \carried _ -> case carried of
          Local.Arrived frame ->
            when
              (busFrameChannel (Local.wireFrame frame) `elem` channels)
              (modifyTVar' notes (++ [Local.wireFrame frame]))
          Local.FrameRejected _ -> throwSTM (userError "valid actor signal was refused")
        units <- traverse (makeUnit client time (ProtocolData.clientStateUnitsCasesItemUnit row)) (ProtocolData.clientStateUnitsCasesItemMade row)
        let lookupUnit name = maybe (ioError (userError "unknown named actor")) pure (KM.lookup (Key.fromText name) units)
            closeUnits = foldr finally detach [end | Unit _ _ _ end <- KM.elems units]
            requested channel nth = do
              frames <- filter ((== channel) . busFrameChannel) <$> readTVarIO sent
              case drop nth frames of { first : _ -> pure first; [] -> ioError (userError ("unknown sent actor request " ++ Text.unpack channel)) }
            resolveCorrelation Nothing = pure Nothing
            resolveCorrelation (Just (ProtocolData.ClientStateUnitsCorrelationIdString correlation)) = pure (Just correlation)
            resolveCorrelation (Just (ProtocolData.ClientStateUnitsCorrelationIdObject earlier)) =
              busFrameCorrelationId
                <$> requested
                  (ProtocolData.clientStateUnitsCorrelationIdObjectSent earlier)
                  (fromInteger (ProtocolData.clientStateUnitsCorrelationIdObjectNth earlier))
            frameOf name correlation payload = BusFrame name correlation (BusFramePayload (objectFields (expanded payload))) Nothing
            run = forM_ (ProtocolData.clientStateUnitsCasesItemSteps row) $ \step -> do
              when (acts step) (atomically (writeTVar settled False))
              case step of
                ProtocolData.ClientStateUnitsStepsItemString -> Time.settle >> atomically (writeTVar settled True)
                ProtocolData.ClientStateUnitsStepsItemPass passed ->
                  Time.advance time (round (duration (ProtocolData.clientStateUnitsStepsItemPassPass passed) * 1000000)) >> atomically (writeTVar settled True)
                ProtocolData.ClientStateUnitsStepsItemInvoke invoked -> do
                  Unit _ _ invoke _ <- lookupUnit (ProtocolData.clientStateUnitsInvokeOf invoked)
                  invoke (ProtocolData.clientStateUnitsInvokeInvoke invoked) (Object (fmap expanded (ProtocolData.clientStateUnitsInvokeArgs invoked)))
                ProtocolData.ClientStateUnitsStepsItemSay said ->
                  Local.local (Client.bus client) . (`Local.Frame` Nothing) $
                    frameOf (ProtocolData.clientStateUnitsSaySay said) (ProtocolData.clientStateUnitsSayCorrelationId said) (ProtocolData.clientStateUnitsSayPayload said)
                ProtocolData.ClientStateUnitsStepsItemDeliver delivered ->
                  Transport.receive input $
                    frameOf
                      (ProtocolData.clientStateUnitsDeliverDeliver delivered)
                      (ProtocolData.clientStateUnitsDeliverCorrelationId delivered)
                      (ProtocolData.clientStateUnitsDeliverPayload delivered)
                ProtocolData.ClientStateUnitsStepsItemAnswer answered -> do
                  original <- requested (ProtocolData.clientStateUnitsAnswerAnswer answered) (fromInteger (ProtocolData.clientStateUnitsAnswerNth answered))
                  payload <- decode (expanded (ProtocolData.clientStateUnitsAnswerPayload answered))
                  Transport.receive input (BusFrame (ProtocolData.clientStateUnitsAnswerReply answered) (busFrameCorrelationId original) payload Nothing)
                ProtocolData.ClientStateUnitsStepsItemQueueReply queuedReply ->
                  atomically $
                    modifyTVar'
                      queued
                      (Map.insertWith (flip (++)) (ProtocolData.clientStateUnitsQueueReplyQueueReply queuedReply) [expanded (ProtocolData.clientStateUnitsQueueReplyResponse queuedReply)])
                ProtocolData.ClientStateUnitsStepsItemReopen _ ->
                  mapM_ (Transport.setState input) [Transport.ConnectionStateReconnecting, Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen]
                ProtocolData.ClientStateUnitsStepsItemDispose disposed -> lookupUnit (ProtocolData.clientStateUnitsDisposeDispose disposed) >>= \(Unit _ _ _ end) -> end
                ProtocolData.ClientStateUnitsStepsItemExpect expected -> forM_ (KM.toList (ProtocolData.clientStateUnitsExpectExpect expected)) $ \(name, properties) -> do
                  Unit values _ _ _ <- lookupUnit (Key.toText name)
                  forM_ (KM.toList properties) $ \(key, stated) -> do
                    let value = expanded stated
                    getter <- maybe (ioError (userError ("unknown actor observation " ++ show key))) pure (Map.lookup (Key.toText key) values)
                    actual <- atomically $ do
                      observed <- getter
                      afterSettle <- readTVar settled
                      when afterSettle (check (matches value observed))
                      pure observed
                    require ("actor observation mismatch " ++ show named ++ " " ++ show key ++ ": " ++ show actual ++ " /= " ++ show value) (matches value actual)
                ProtocolData.ClientStateUnitsStepsItemEnded ended -> forM_ (KM.toList (ProtocolData.clientStateUnitsEndedEnded ended)) $ \(name, properties) -> do
                  Unit _ endings _ _ <- lookupUnit (Key.toText name)
                  forM_ properties $ \propertyName -> do
                    end <- maybe (ioError (userError "unknown ended actor observation")) pure (Map.lookup propertyName endings)
                    require "actor observation did not end" =<< end
                ProtocolData.ClientStateUnitsStepsItemSentCount counted -> do
                  frames <- filter ((== ProtocolData.clientStateUnitsSentCountSent counted) . busFrameChannel) <$> readTVarIO sent
                  require "actor sent count mismatch" (toInteger (length frames) == ProtocolData.clientStateUnitsSentCountCount counted)
                ProtocolData.ClientStateUnitsStepsItemSentPayloads stated -> do
                  frames <- filter ((== ProtocolData.clientStateUnitsSentPayloadsSent stated) . busFrameChannel) <$> readTVarIO sent
                  let payloads = toJSON (map expanded (ProtocolData.clientStateUnitsSentPayloadsPayloads stated))
                  require
                    ("actor sent payload mismatch " ++ show named ++ ": " ++ show frames)
                    (matches payloads (toJSON (map (Object . busFramePayloadAdditionalProperties . busFramePayload) frames)))
                ProtocolData.ClientStateUnitsStepsItemNothingSent _ -> require "actor unexpectedly sent a request" . null =<< readTVarIO sent
                ProtocolData.ClientStateUnitsStepsItemBusDestroyed destroyed | not (ProtocolData.clientStateUnitsBusDestroyedBusDestroyed destroyed) -> do
                  probe <- newTVarIO False
                  detachProbe <- Local.tapLocal (Client.bus client) (\_ _ -> writeTVar probe True)
                  Local.local (Client.bus client) (Local.Frame (BusFrame "state-unit:test-probe" Nothing (BusFramePayload mempty) Nothing) Nothing)
                  require "actor destroyed its client's bus" =<< readTVarIO probe
                  detachProbe
                ProtocolData.ClientStateUnitsStepsItemHeard expected -> do
                  Time.settle
                  frames <- atomically (do values <- readTVar notes; writeTVar notes []; pure values)
                  let expectedFrame entry = do
                        correlation <- resolveCorrelation (ProtocolData.clientStateUnitsHeardItemCorrelationId entry)
                        pure
                          ( Object
                              ( KM.fromList
                                  ( [ ("channel", String (ProtocolData.clientStateUnitsHeardItemChannel entry)),
                                      ("payload", expanded (ProtocolData.clientStateUnitsHeardItemPayload entry))
                                    ]
                                      ++ maybe [] (\value -> [("correlationId", String value)]) correlation
                                  )
                              )
                          )
                  expectedFrames <- traverse expectedFrame (ProtocolData.clientStateUnitsHeardHeard expected)
                  let actual = toJSON [Object (KM.fromList ([("channel", String (busFrameChannel frame)), ("payload", Object (busFramePayloadAdditionalProperties (busFramePayload frame)))] ++ maybe [] (\value -> [("correlationId", String value)]) (busFrameCorrelationId frame))) | frame <- frames]
                  require ("actor heard mismatch " ++ show named ++ ": " ++ show actual ++ " /= " ++ show expectedFrames) (matches (toJSON expectedFrames) actual)
                _ -> ioError (userError ("unimplemented actor case step " ++ show step))
        run `finally` (closeUnits `finally` Tasks.dispose tasks)
    require ("actor case did not settle: " ++ show named) (result == Just ())
  putStrLn "PASS every shared mark, yield, gather, match, beckon and jobs state-unit case"
