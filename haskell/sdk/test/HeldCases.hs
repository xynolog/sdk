{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | 'Xynolog.Job.claim': a worker's claims, and the jobs it comes to hold.
--
-- The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
-- conformance suite holds them on the wire. These are the same rules over a
-- transport the test answers, where a moment between two frames can be chosen,
-- and those the suite leaves to an SDK's own tests: a client of several
-- workers, an error cut to its longest, and a commit under way when its attempt
-- ends.
module HeldCases (heldCases, heldClockCases) where

import ClockCases (Scenario (..), clockCasesFor)
import Control.Concurrent.Async (async, cancel, poll, wait, waitCatch, withAsync)
import Control.Concurrent.STM
import Control.Exception (throwIO, try)
import Control.Monad (foldM, forM, forM_, replicateM, replicateM_, void)
import ControlledTime qualified as Time
import Data.Aeson (Value (..), object, toJSON, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (toList)
import Data.List (find, sort)
import Data.Maybe (isJust, isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import JobStage
import Streaming.Prelude qualified as Stream
import Xynolog.Channels (channelNames)
import Xynolog.Claims (jobClaimChannels, jobCommitChannels)
import Xynolog.Client qualified as Client
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..))
import Xynolog.Job qualified as Job
import Xynolog.ProtocolData (ClientClockCasesSubject (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Tables (retryRules)
import Xynolog.Timing (errorsKeptForFirstReaderCount, jobClaimTimeoutMs)
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types
import Xynolog.Worker qualified as Worker

-- | Each of failures is a code a failure reply states, and the one its request
-- fails as.
heldCases :: FilePath -> [(Text, Code.BusRequestCode)] -> IO ()
heldCases protocol failures = do
  namedCases "a worker's claims" (listing ++ claiming)
  namedCases "a held job" (holdingOne ++ stops)
  namedCases "a held job's commits" (commits failures)
  namedCases "a worker's vitals and stalls" (vitals ++ stalls)
  namedCases "the worker suite's jobs, one of each kind" [("a job of each kind is described and done as its case states", eachKind protocol)]

-- ── What the cases are made of ──────────────────────────────────────────

-- | A filter of the mark jobs of a motivation.
marks :: Text -> Value
marks motivation = object ["jobType" .= ("mark" :: Text), "params" .= object ["motivation" .= motivation]]

everything :: [Value]
everything = map marks ["highlighting", "commenting", "assessing", "linking", "tagging"] ++ [object ["jobType" .= ("yield" :: Text), "params" .= object ["yields" .= ("resource" :: Text)]]]

taking :: [Value] -> IO Worker.Worker
taking filters = do
  accepts <- mapM decoded filters
  Worker.newWorker accepts Nothing Nothing

-- | A worker's claims at the stage's client.
claimsOf :: Stage -> Worker.Worker -> Maybe ClaimOptions -> IO Worker.Claims
claimsOf stage = Job.claim (Client.job (client stage))

-- | The claims of a worker made for them.
claimingAt :: Stage -> [Value] -> IO Worker.Claims
claimingAt stage filters = taking filters >>= \worker -> claimsOf stage worker Nothing

noOptions :: ClaimOptions
noOptions =
  ClaimOptions
    { claimOptionsJobClaimTimeoutMs = Nothing,
      claimOptionsHeldJobStallMs = Nothing,
      claimOptionsHeldJobStallCheckMs = Nothing,
      claimOptionsMarkCommitTimeoutMs = Nothing,
      claimOptionsMarkCommitAgainMs = Nothing
    }

-- | A plain highlighting job.
aMark :: Text -> Value
aMark identity = running identity "mark" [] highlighting

found :: Integer -> IO MarkJobResult
found count = decoded (object ["found" .= count])

-- | Completes a held mark job that found nothing.
finish :: Worker.SomeHeldJob -> IO JobReply
finish job = asMark job >>= \held' -> found 0 >>= \result -> Worker.complete held' result Nothing

asMark :: Worker.SomeHeldJob -> IO (Worker.HeldJob MarkJobResult)
asMark job = case job of
  Worker.HeldMark held' -> pure held'
  Worker.HeldYield _ -> ioError (userError "it is no mark job")

failing :: Worker.SomeHeldJob -> Text -> Maybe JobFailure -> Maybe [Instrument] -> IO JobReply
failing job problem failure instrument = Worker.withHeldJob job (\held' -> Worker.fail held' problem failure instrument)

releasing :: Worker.SomeHeldJob -> Maybe JobReached -> Maybe [Instrument] -> IO JobReply
releasing job reached instrument = Worker.withHeldJob job (\held' -> Worker.release held' reached instrument)

told :: Worker.SomeHeldJob -> IO Bool
told job = atomically (Worker.withHeldJob job Worker.cancelled)

nameOf :: Worker.SomeHeldJob -> Value
nameOf = toJSON . Worker.jobId

-- | What a worker states it did something with: the model named.
used :: Text -> IO (Maybe [Instrument])
used model = Just . pure <$> decoded (object ["name" .= model])

resource :: Text -> IO ResourceId
resource = decoded . String

-- | A job's end, as it is said: what its type is, and more.
endSaid :: Text -> Text -> [(Key.Key, Value)] -> Value
endSaid identity outcome more = with more (object ["jobId" .= identity, "attempt" .= (1 :: Integer), "outcome" .= outcome])

-- | The end of a job that was given back.
givenBack :: Text -> Value
givenBack identity = endSaid identity "released" []

refusedWith :: Text -> Value
refusedWith message = object ["message" .= message]

claimAnswer, askAgainWait :: Integer
claimAnswer = jobClaimTimeoutMs
askAgainWait = Settings.jobAskAgainMs Settings.protocolClientTiming

-- | Everything said of a job, in order: what it reached, and its end.
saidOf :: Stage -> IO [(Text, Value)]
saidOf stage = do
  frames <- map sentFrame <$> sentSoFar stage
  pure [(busFrameChannel frame, Object (busFramePayloadAdditionalProperties (busFramePayload frame))) | frame <- frames, busFrameChannel frame `elem` ["job:report-progress", "job:checkpoint", "job:settle"]]

-- ── A client says which workers it runs, and each claims when it is idle ──

listing :: [(String, IO ())]
listing =
  [ ( "a worker says nothing until its claims are read",
      withStage [] $ \stage -> do
        _ <- claimingAt stage everything
        quiet
        channelsSent stage >>= \sent' -> equal "sent" sent' []
    ),
    ( "a client lists a worker as it is, and the worker claims by its id",
      withStage [] $ \stage -> do
        let cursor = object ["next" .= (1200 :: Integer), "size" .= (800 :: Integer), "found" .= (4 :: Integer), "emitted" .= (3 :: Integer), "errors" .= (0 :: Integer)]
            engine = object ["provider" .= ("anthropic" :: Text), "model" .= ("a-model" :: Text)]
            limits = object ["contextTokens" .= (200000 :: Integer), "maxOutputTokens" .= (8000 :: Integer)]
        offer stage . with ["attempt" .= (4 :: Integer)] $
          running "job-1" "mark" ["retryCount" .= (1 :: Integer), "maxRetries" .= (3 :: Integer), "completedUnits" .= ["Person" :: Text], "unitCursors" .= object ["Place" .= cursor]] (with ["density" .= (3 :: Integer)] highlighting)
        accepts <- mapM decoded [marks "highlighting"]
        known <- decoded limits
        worker <- decoded engine >>= \does -> Worker.newWorker accepts (Just does) (Just known)
        job <- claimsOf stage worker Nothing >>= held stage
        listed <- payloadsOn stage "job:register-workers"
        named <- case listed of
          [list] | Just name@(String _) <- look ["client"] list -> pure name
          _ -> ioError (userError ("the client said no list with its id: " ++ show listed))
        equal
          "the list"
          listed
          [object ["client" .= named, "number" .= (1 :: Integer), "workers" .= [object ["id" .= Worker.workerId worker, "accepts" .= [marks "highlighting"], "engine" .= engine, "limits" .= limits]]]]
        payloadsOn stage "job:claim" >>= \claimed -> equal "the claim" claimed [object ["worker" .= Worker.workerId worker]]
        equal "the job's id" (nameOf job) (String "job-1")
        equal "the job's type" (Worker.jobType job) JobTypeMark
        equal "the job's resource" (toJSON (Worker.resourceId job)) (String "res-1")
        equal "the job's params" (toJSON (Worker.params job)) (object ["resourceId" .= ("res-1" :: Text), "motivation" .= ("highlighting" :: Text), "density" .= (3 :: Integer)])
        equal "its retries and its attempt" (Worker.retryCount job, Worker.maxRetries job, toJSON (Worker.attempt job)) (1, 3, Number 4)
        equal "the units it finished" (Worker.completedUnits job) ["Person"]
        equal "the cursors of its units" (toJSON (Worker.unitCursors job)) (object ["Place" .= cursor])
        told job >>= \stop -> equal "told to stop" stop False
        void (finish job)
    ),
    ( "a held job is accepted when a filter of its worker states what it is",
      withStage [] $ \stage -> do
        forM_ [highlighting, tagging] (offer stage . running "job-1" "mark" [])
        claims <- claimingAt stage [marks "highlighting"]
        accepted <- replicateM 2 $ do
          job <- held stage claims
          Worker.withHeldJob job Worker.accepted <$ finish job
        equal "accepted" accepted [True, False]
    ),
    ( "the workers of a client are one list, and none claims before it is answered",
      withStage [Lost, Lost] $ \stage -> do
        workers <- mapM taking [everything, [marks "tagging"]]
        claims <- forM workers (\worker -> claimsOf stage worker Nothing)
        case claims of
          [first, second] -> do
            one <- given stage first
            _ <- awaitSent stage "job:register-workers" 1
            another <- given stage second
            quiet
            -- The list that was said as the first was read is unanswered, and
            -- the second worker is on the one after it.
            payloadsOn stage "job:register-workers" >>= \lists -> equal "lists said" (length lists) 1
            passing stage claimAnswer
            listed <- awaitSent stage "job:register-workers" 2
            equal "their numbers" (map (look ["number"]) listed) [Just (Number 1), Just (Number 2)]
            equal "the client's id in each" (length (Set.fromList (map (fmap show . look ["client"]) listed))) 1
            let ids = map (Just . toJSON . Worker.workerId) workers
                workersOf list = case look ["workers"] list of Just (Array listed') -> map (look ["id"]) (toList listed'); _ -> []
            equal "the last list is the whole of them" (map workersOf (drop 1 listed)) [ids]
            passing stage claimAnswer
            payloadsOn stage "job:claim" >>= \claimed -> equal "claims before an answer" claimed []
            -- The third is answered, and each claims for itself.
            pass stage askAgainWait
            claimed <- awaitSent stage "job:claim" 2
            equal "each claims for itself" (Set.fromList (map (show . look ["worker"]) claimed)) (Set.fromList (map show ids))
            forM_ [one, another] $ \reading ->
              reading >>= \handed -> case handed of
                Just (Left refusal) -> equal "what an unanswered list is refused as" (claimRefusalCode refusal) (Just Code.BusRequestTimeout)
                _ -> ioError (userError "a list nobody answered was refused to nobody")
          _ -> ioError (userError "two claims were made")
    ),
    ( "an engine's limits are said in a list when they become known and when they change",
      withStage [] $ \stage -> do
        worker <- taking everything
        _ <- claimsOf stage worker Nothing >>= given stage
        _ <- awaitSent stage "job:claim" 1
        let limits (tokens :: Integer) = decoded (object ["contextTokens" .= tokens, "maxOutputTokens" .= (8000 :: Integer)])
        limits 200000 >>= Worker.setLimits worker
        _ <- awaitSent stage "job:register-workers" 2
        limits 200000 >>= Worker.setLimits worker
        quiet
        limits 100000 >>= Worker.setLimits worker
        listed <- awaitSent stage "job:register-workers" 3
        let said list = case look ["workers"] list of Just (Array workers) -> map (look ["limits", "contextTokens"]) (toList workers); _ -> []
        equal "the limits said" (map said listed) [[Nothing], [Just (Number 200000)], [Just (Number 100000)]]
        last' <- limits 100000
        Worker.limits worker >>= \known -> equal "the worker's own" known (Just last')
    ),
    ( "what an earlier run of the program left is ended before anybody claims",
      withStage [] $ \stage -> do
        holdNow stage [with ["worker" .= ("6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11" :: Text)] (aMark "job-1")]
        offer stage (aMark "job-2")
        job <- claimingAt stage everything >>= held stage
        channelsSent stage >>= \order -> equal "the order" order ["job:register-workers", "job:settle", "job:claim"]
        payloadsOn stage "job:settle" >>= \ends -> equal "the end" ends [endSaid "job-1" "failed" ["failureClass" .= ("transient" :: Text), "error" .= ("The program that was doing this job ended without saying how it went." :: Text)]]
        void (finish job)
    ),
    ( "a worker waits for the stream to open before it says anything",
      withStage [] $ \stage -> do
        drops stage
        offer stage (aMark "job-1")
        reading <- claimingAt stage everything >>= given stage
        quiet
        channelsSent stage >>= \sent' -> equal "sent before it opens" sent' []
        opens stage
        _ <- reading
        channelsSent stage >>= \order -> equal "sent once it is open" order ["job:register-workers", "job:claim"]
    ),
    ( "a stream that does not name what claiming reads cannot carry a worker's claims",
      forM_ jobClaimChannels $ \left ->
        Time.newTime >>= \time -> withStageAt time (filter (/= left) workersChannels) [] $ \stage -> do
          claims <- claimingAt stage everything
          refusal <- refused stage claims
          equal "its code" (claimRefusalCode refusal) (Just Code.BusRequestUnsubscribed)
          require ("the refusal does not name " ++ Text.unpack left) (left `Text.isInfixOf` claimRefusalMessage refusal)
          given stage claims >>= id >>= require "the claiming has not ended" . isNothing
          channelsSent stage >>= \sent' -> equal "sent" sent' []
    ),
    ( "claims whose waits are no waits are refused",
      withStage [] $ \stage -> do
        worker <- taking everything
        forM_ [noOptions {claimOptionsHeldJobStallCheckMs = Just 0}, noOptions {claimOptionsJobClaimTimeoutMs = Just (-1)}, noOptions {claimOptionsMarkCommitTimeoutMs = Just (-1)}] $ \options -> do
          made <- try (claimsOf stage worker (Just options))
          equal "refused" (either Just (const Nothing) made) (Just Worker.InvalidClaimOptions)
    )
  ]

claiming :: [(String, IO ())]
claiming =
  [ ( "a worker claims again as soon as an end is answered, however it ended",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2", "job-3"]
        claims <- claimingAt stage everything
        completed <- held stage claims >>= finish
        require "a completion was not taken" (jobReplyAccepted completed)
        equal "how it stands once complete" (look ["status"] (toJSON (jobReplyJob completed))) (Just "complete")
        second <- held stage claims
        equal "the second" (nameOf second) "job-2"
        failed <- failing second "kaboom" Nothing Nothing
        equal "how it stands once failed" (look ["error"] (toJSON (jobReplyJob failed))) (Just "kaboom")
        third <- held stage claims
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims" (length claimed) 3
        released <- releasing third Nothing Nothing
        require "a job given back does not wait for somebody again" (isJust (look ["lastAttempt"] (toJSON (jobReplyJob released))))
        equal "how it stands once given back" (look ["status"] (toJSON (jobReplyJob released))) (Just "pending")
        -- The end asks, and is told nothing is pending.
        awaitSent stage "job:claim" 4 >>= \claimed -> equal "claims in all" (length claimed) 4
    ),
    ( "an end the queue did not take is an answer, and counts as no completion",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        job <- held stage claims
        script stage "job:settle" [object ["accepted" .= False, "job" .= with ["attempt" .= (2 :: Integer)] (running "job-1" "mark" ["revision" .= (5 :: Integer)] highlighting)]]
        reply <- finish job
        equal "whether it was taken" (jobReplyAccepted reply) False
        equal "the attempt that runs" (look ["attempt"] (toJSON (jobReplyJob reply))) (Just (Number 2))
        _ <- awaitSent stage "job:claim" 2
        Worker.vitals claims >>= \seen -> equal "completed" (workerVitalsJobsCompleted seen) 0
    ),
    ( "an announcement of a job it takes makes an idle worker claim, and no other does",
      withStage [] $ \stage -> do
        worker <- taking [marks "tagging"]
        reading <- claimsOf stage worker Nothing >>= given stage
        _ <- awaitSent stage "job:claim" 1
        let somebodys = running "job-5" "mark" [] tagging
        announce stage (waiting "highlighting")
        announce stage somebodys
        announce stage (with ["worker" .= ("somebody else's worker" :: Text)] somebodys)
        relay stage (object ["jobId" .= ("job-5" :: Text)])
        quiet
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims for a job it does not take, or that is somebody's" (length claimed) 1
        announce stage (waiting "tagging")
        awaitSent stage "job:claim" 2 >>= \claimed -> equal "claims for one it takes" (length claimed) 2
        -- It is said to hold a job it never heard of: the claim's answer was
        -- lost.
        offer stage (running "job-1" "mark" [] tagging)
        announce stage (with ["worker" .= Worker.workerId worker] (running "job-1" "mark" [] tagging))
        _ <- reading
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims for one it is said to hold" (length claimed) 3
    ),
    ( "an announcement while a job is held causes no claim, and the end does",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        job <- claimingAt stage everything >>= held stage
        announce stage (waiting "highlighting")
        quiet
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims while holding a job" (length claimed) 1
        _ <- finish job
        awaitSent stage "job:claim" 2 >>= \claimed -> equal "claims once it ended" (length claimed) 2
    ),
    ( "an announcement during a claim in flight earns exactly one more, read or refused",
      forM_ [\stage -> announce stage (waiting "highlighting") >> announce stage (waiting "commenting"), \stage -> refuseAnnouncement stage >> refuseAnnouncement stage] $ \twice ->
        withStage [Answered, AnsweredAfter 50] $ \stage -> do
          _ <- claimingAt stage everything >>= given stage
          _ <- awaitSent stage "job:claim" 1
          twice stage
          quiet
          payloadsOn stage "job:claim" >>= \claimed -> equal "claims while one is in flight" (length claimed) 1
          passing stage 50
          awaitSent stage "job:claim" 2 >>= \claimed -> equal "claims after it" (length claimed) 2
          pass stage 200
          payloadsOn stage "job:claim" >>= \claimed -> equal "claims until the next idle moment" (length claimed) 2
    ),
    ( "a refused announcement is stamped as heard, wakes an idle worker, and has a held job's status asked for",
      withStage [] $ \stage -> do
        claims <- claimingAt stage [marks "tagging"]
        reading <- given stage claims
        _ <- awaitSent stage "job:claim" 1
        Worker.vitals claims >>= \seen -> equal "heard before" (workerVitalsLastQueuedEventAt seen) Nothing
        -- No filter can be compared with what cannot be read.
        offer stage (running "job-1" "mark" [] tagging)
        refuseAnnouncement stage
        _ <- reading
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims" (length claimed) 2
        Worker.vitals claims >>= require "it was received, and is not stamped as heard" . isJust . workerVitalsLastQueuedEventAt
        refuseAnnouncement stage
        awaitSent stage "job:status-requested" 1 >>= \asked -> equal "what is asked of the job held" asked [object ["jobId" .= ("job-1" :: Text)]]
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims while holding a job" (length claimed) 2
    ),
    ( "the list is said again when the stream opens again, and the worker claims once it is answered",
      withStage [] $ \stage -> do
        _ <- claimingAt stage everything >>= given stage
        _ <- awaitSent stage "job:claim" 1
        drops stage
        quiet
        channelsSent stage >>= \order -> equal "said while it is down" order ["job:register-workers", "job:claim"]
        opens stage
        _ <- awaitSent stage "job:claim" 2
        channelsSent stage >>= \order -> equal "said once it is open" order ["job:register-workers", "job:claim", "job:register-workers", "job:claim"]
    ),
    ( "a refusal is handed over with its code, and nothing pending is not one",
      withStage [] $ \stage -> do
        claims <- claimingAt stage everything
        refuse stage "job:claim" [refusedWith "the queue could not be read"]
        refusal <- refused stage claims
        equal "one that states no code is a rejection" refusal (ClaimRefusal {claimRefusalCode = Just Code.BusRequestRejected, claimRefusalMessage = "the queue could not be read"})
        quiet
        payloadsOn stage "job:claim" >>= \claimed -> equal "it does not ask again by itself" (length claimed) 1
        announce stage (waiting "highlighting")
        _ <- awaitSent stage "job:claim" 2
        offer stage (aMark "job-1")
        announce stage (waiting "highlighting")
        _ <- held stage claims
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims" (length claimed) 3
    ),
    ( "a queue that does not know the worker is told again, and a second time is a refusal",
      withStage [] $ \stage -> do
        let unknown = object ["message" .= ("no such worker" :: Text), "code" .= ("not-registered" :: Text)]
        refuse stage "job:claim" [unknown]
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        job <- held stage claims
        channelsSent stage >>= \order -> equal "it is told again" order ["job:register-workers", "job:claim", "job:register-workers", "job:claim"]
        refuse stage "job:claim" [unknown, unknown]
        _ <- finish job
        refusal <- refused stage claims
        equal "the second" (claimRefusalCode refusal) (Just Code.BusRequestNotRegistered)
        quiet
        lists <- length <$> payloadsOn stage "job:register-workers"
        claimed <- length <$> payloadsOn stage "job:claim"
        equal "lists and claims" (lists, claimed) (3, 4)
    ),
    ( "a reply that names no job is refused here, never held, and the next announcement claims",
      do
        let whole = aMark "job-1"
        forM_ [object ["status" .= ("running" :: Text)], within "metadata" (without "id") whole, within "metadata" (with ["type" .= ("weave" :: Text)]) whole, without "params" whole, without "attempt" whole] $ \job ->
          withStage [] $ \stage -> do
            offer stage job
            claims <- claimingAt stage everything
            refusal <- refused stage claims
            equal ("a failure of this worker's own, under no bus code: " ++ show job) (claimRefusalCode refusal) Nothing
            offer stage whole
            announce stage (waiting "highlighting")
            _ <- held stage claims
            payloadsOn stage "job:claim" >>= \claimed -> equal "claims" (length claimed) 2
    ),
    ( "a claim nobody answers is given up after its timeout, reported, and made again",
      withStage [Answered, Lost] $ \stage -> do
        worker <- taking everything
        claims <- claimsOf stage worker (Just noOptions {claimOptionsJobClaimTimeoutMs = Just 20})
        reading <- given stage claims
        _ <- awaitSent stage "job:claim" 1
        passing stage 20
        reading >>= \handed -> equal "its code" (fmap (either claimRefusalCode (const Nothing)) handed) (Just (Just Code.BusRequestTimeout))
        offer stage (aMark "job-1")
        again <- given stage claims
        from <- Time.now (clock stage)
        Time.awaitDue (clock stage) (from + askAgainWait * 1000000)
        pass stage (askAgainWait - 1)
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims before the wait is over" (length claimed) 1
        pass stage 1
        void again
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims after it" (length claimed) 2
    ),
    ( "what nobody reads is kept: a job, and the latest refusals",
      withStage [] $ \stage -> do
        let beyond = 3 :: Int
            kept = fromInteger errorsKeptForFirstReaderCount
            reasons = ["refused " <> Text.pack (show serial) | serial <- [1 .. kept + beyond]]
        claims <- claimingAt stage everything
        first <- given stage claims
        _ <- awaitSent stage "job:claim" 1
        refuse stage "job:claim" [refusedWith "the first"]
        announce stage (waiting "highlighting")
        _ <- first
        forM_ (zip [3 ..] reasons) $ \(count, reason) -> do
          refuse stage "job:claim" [refusedWith reason]
          announce stage (waiting "highlighting")
          awaitSent stage "job:claim" count
        heard <- replicateM kept (refused stage claims)
        equal "the latest, in order" (map claimRefusalMessage heard) (drop beyond reasons)
    ),
    ( "readers of the same claims take turns",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2"]
        claims <- claimingAt stage everything
        one <- given stage claims
        another <- given stage claims
        names <- newTQueueIO
        readers <- forM [one, another] $ \reading -> async (reading >>= \handed -> atomically (writeTQueue names handed))
        first <- atomically (readTQueue names)
        quiet
        waitingStill <- atomically (isEmptyTQueue names)
        require "a second job was handed over while the first is held" waitingStill
        jobOf first >>= void . finish
        second <- atomically (readTQueue names)
        jobOf first >>= \job -> equal "the first" (nameOf job) "job-1"
        jobOf second >>= \job -> equal "the second" (nameOf job) "job-2"
        mapM_ wait readers
    )
  ]
  where
    jobOf handed = case handed of
      Just (Right job) -> pure job
      _ -> ioError (userError "no job was handed over")

-- ── The held job ────────────────────────────────────────────────────────

holdingOne :: [(String, IO ())]
holdingOne =
  [ ( "a held job says what it reached, and its end, by its job and its attempt",
      withStage [] $ \stage -> do
        offer stage (with ["attempt" .= (2 :: Integer)] (running "job-1" "mark" ["retryCount" .= (1 :: Integer)] highlighting))
        job <- claimingAt stage everything >>= held stage >>= asMark
        let cursor = object ["next" .= (1200 :: Integer), "size" .= (800 :: Integer), "found" .= (4 :: Integer), "emitted" .= (3 :: Integer), "errors" .= (0 :: Integer)]
        decoded (object ["percentage" .= (40 :: Integer)]) >>= Worker.progress job
        decoded (object ["completedUnits" .= ["Person" :: Text], "unitCursors" .= object ["Place" .= cursor]]) >>= Worker.checkpoint job
        on <- resource "res-1"
        annotation <- decoded (annotated "ann-1")
        Worker.commit job on [annotation] Nothing
        _ <- found 9 >>= \result -> Worker.complete job result Nothing
        let named more = with more (object ["jobId" .= ("job-1" :: Text), "attempt" .= (2 :: Integer)])
        saidOf stage >>= \said ->
          equal
            "what it said"
            said
            [ ("job:report-progress", named ["progress" .= object ["percentage" .= (40 :: Integer)]]),
              ("job:checkpoint", named ["completedUnits" .= ["Person" :: Text], "unitCursors" .= object ["Place" .= cursor]]),
              ("job:settle", named ["outcome" .= ("completed" :: Text), "result" .= object ["found" .= (9 :: Integer)]])
            ]
        scopes <- map (busFrameScope . sentFrame) <$> sentSoFar stage
        require "a message of a job is scoped" (all isNothing scopes)
    ),
    ( "a yield job is held with the context that came beside it",
      withStage [] $ \stage -> do
        let context = gathered (object ["kind" .= ("annotation" :: Text), "annotation" .= annotated "ann-7", "sourceResource" .= described "res-1"])
            made = object ["truncated" .= False, "citations" .= (2 :: Integer), "citationsDropped" .= (1 :: Integer)]
        offerReply stage (object ["job" .= running "job-1" "yield" [] generation, "context" .= context])
        some <- claimingAt stage everything >>= held stage
        case some of
          Worker.HeldYield job -> do
            equal "the context among its params" (KM.lookup "context" (jobParamsAdditionalProperties (Worker.params job))) (Just context)
            case Worker.description job of
              Worker.YieldDescription (YieldJobParamsGenerationJobParams makes) -> equal "the context it describes" (toJSON (generationJobParamsContext makes)) context
              Worker.YieldDescription other -> ioError (userError ("it makes no resource: " ++ show other))
            _ <- decoded made >>= \result -> Worker.complete job result Nothing
            payloadsOn stage "job:settle" >>= \ends -> equal "its result" (map (look ["result"]) ends) [Just made]
          Worker.HeldMark _ -> ioError (userError "the job is a yield job")
    ),
    ( "a job whose params are not its job type's is failed at once, and never handed over",
      withStage [] $ \stage -> do
        let context = gathered (object ["kind" .= ("resource" :: Text), "resource" .= described "res-1"])
            wrong identity problem = endSaid identity "failed" ["error" .= (problem :: Text), "failureClass" .= ("deterministic" :: Text)]
        offerReply stage (object ["job" .= running "job-1" "yield" [] (without "title" generation), "context" .= context])
        offer stage (running "job-2" "mark" [] (with ["density" .= ("many" :: Text)] highlighting))
        -- The queue gives what it is made from, or it cannot be made.
        offer stage (running "job-3" "yield" [] generation)
        offer stage (aMark "job-4")
        job <- claimingAt stage everything >>= held stage
        equal "the job handed over" (nameOf job) "job-4"
        payloadsOn stage "job:claim" >>= \claimed -> equal "it goes on claiming after each" (length claimed) 4
        payloadsOn stage "job:settle" >>= \ends ->
          equal
            "their ends"
            ends
            [ wrong "job-1" "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`",
              wrong "job-2" "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed",
              wrong "job-3" "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`"
            ]
    ),
    ( "each call of a held job says the instrument it was given, and the job keeps none",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2", "job-3", "job-4"]
        claims <- claimingAt stage everything
        on <- resource "res-1"
        first <- held stage claims >>= asMark
        decoded (object ["percentage" .= (40 :: Integer)]) >>= Worker.progress first
        decoded (object ["completedUnits" .= ["Person" :: Text]]) >>= Worker.checkpoint first
        modelA <- used "a"
        forM_ [("ann-1", modelA), ("ann-2", Nothing)] $ \(identity, instrument) ->
          decoded (annotated identity) >>= \annotation -> Worker.commit first on [annotation] instrument
        _ <- found 0 >>= \result -> Worker.complete first result Nothing
        second <- held stage claims >>= asMark
        _ <- used "b" >>= \instrument -> found 0 >>= \result -> Worker.complete second result instrument
        third <- held stage claims
        _ <- used "c" >>= failing third "the model timed out" Nothing
        fourth <- held stage claims
        _ <- used "d" >>= releasing fourth Nothing
        frames <- map sentFrame <$> sentSoFar stage
        let said = [(busFrameChannel frame, KM.lookup "instrument" (busFramePayloadAdditionalProperties (busFramePayload frame))) | frame <- frames, busFrameChannel frame `elem` ["job:report-progress", "job:checkpoint", "mark:commit", "job:settle"]]
            model (name :: Text) = Just (toJSON [object ["name" .= name]])
        equal
          "what each said"
          said
          [ ("job:report-progress", Nothing),
            ("job:checkpoint", Nothing),
            ("mark:commit", model "a"),
            ("mark:commit", Nothing),
            ("job:settle", Nothing),
            ("job:settle", model "b"),
            ("job:settle", model "c"),
            ("job:settle", model "d")
          ]
    ),
    ( "a failure and a release say what was reached",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2"]
        claims <- claimingAt stage everything
        let units = ["Person"]
        first <- held stage claims
        _ <- failing first "the answer was withheld" (Just JobFailure {jobFailureCompletedUnits = Just units, jobFailureUnitCursors = Nothing, jobFailureFailureClass = Just FailureClassWithheld}) Nothing
        second <- held stage claims
        _ <- releasing second (Just JobReached {jobReachedCompletedUnits = Just units, jobReachedUnitCursors = Nothing}) Nothing
        payloadsOn stage "job:settle" >>= \ends ->
          equal
            "their ends"
            ends
            [ endSaid "job-1" "failed" ["error" .= ("the answer was withheld" :: Text), "completedUnits" .= units, "failureClass" .= ("withheld" :: Text)],
              endSaid "job-2" "released" ["completedUnits" .= units]
            ]
    ),
    ( "an error longer than its schema allows is cut to its longest, by whole characters",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        job <- claimingAt stage everything >>= held stage
        _ <- failing job (Text.replicate 2001 "é") Nothing Nothing
        payloadsOn stage "job:settle" >>= \ends -> equal "its error" (map (look ["error"]) ends) [Just (String (Text.replicate 2000 "é"))]
    ),
    ( "an end is said until it is answered, and the job is held until then",
      withStage [Answered, Answered, Lost] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        job <- held stage claims
        -- The first is lost, the second refused, and the third is answered.
        refuse stage "job:settle" [nobodyConnected, nobodyConnected]
        withAsync (finish job) $ \ending -> do
          _ <- awaitSent stage "job:settle" 1
          announce stage (waiting "highlighting")
          passing stage claimAnswer
          payloadsOn stage "job:claim" >>= \claimed -> equal "claims while it holds the job still" (length claimed) 1
          Worker.vitals claims >>= require "the job is in hand no more" . isJust . workerVitalsActiveJob
          passing stage askAgainWait
          _ <- awaitSent stage "job:settle" 2
          passing stage askAgainWait
          wait ending >>= require "its end was not taken" . jobReplyAccepted
        ends <- payloadsOn stage "job:settle"
        equal "how often it was said" (length ends) 3
        equal "it is said alike each time" (Set.size (Set.fromList (map show ends))) 1
        awaitSent stage "job:claim" 2 >>= \claimed -> equal "claims once it is answered" (length claimed) 2
    ),
    ( "an end the queue refuses is said once more as a failure, and its call is told of the refusal",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        refuse stage "job:settle" [refusedWith "no such category"]
        job <- claimingAt stage everything >>= held stage >>= asMark
        instrument <- used "a"
        result <- found 9
        outcome <- try (Worker.complete job result instrument)
        equal "what its call is told" (either codeOf (const Nothing) outcome) (Just "bus.rejected")
        ends <- payloadsOn stage "job:settle"
        equal "the end said once more" (drop 1 ends) [endSaid "job-1" "failed" ["error" .= ("no such category" :: Text)]]
        awaitSent stage "job:claim" 2 >>= \claimed -> equal "the attempt is over" (length claimed) 2
    ),
    ( "an end that cannot be sent as it was given is said as a failure, and its call is told why",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        job <- claimingAt stage everything >>= held stage >>= asMark
        -- An instrument, where one is stated, names something.
        outcome <- found 9 >>= \result -> try (Worker.complete job result (Just []))
        equal "what its call is told" outcome (Left (TransportError Code.TransportError "outgoing payload is not its channel's" Nothing Nothing))
        payloadsOn stage "job:settle" >>= \ends -> equal "what is said" ends [endSaid "job-1" "failed" ["error" .= ("outgoing payload is not its channel's" :: Text)]]
    ),
    ( "the work is signalled when a stop is asked for or its attempt is over",
      do
        let finished = ended (standing 4 []) (object ["outcome" .= ("failed" :: Text), "error" .= ("it took too long" :: Text)])
        forM_ [with ["job" .= standing 4 stopAsked] itsId, with ["job" .= standing 4 ["attempt" .= (2 :: Integer)]] itsId, with ["job" .= finished] itsId, itsId] $ \said ->
          withStage [] $ \stage -> do
            offer stage (aMark "job-1")
            job <- claimingAt stage everything >>= held stage
            -- Another job's stop, a report of its own, and a copy older than one
            -- that was heard already.
            announce stage (within "metadata" (with ["id" .= ("job-7" :: Text)]) (standing 4 stopAsked))
            announce stage (standing 3 ["progress" .= object ["percentage" .= (5 :: Integer)]])
            announce stage (standing 3 stopAsked)
            quiet
            told job >>= \stop -> equal "told to stop for no reason of its own" stop False
            relay stage said
            atomically (Worker.withHeldJob job Worker.cancelled >>= check)
            releasing job Nothing Nothing >>= require "it could not be given back" . jobReplyAccepted
    ),
    ( "a worker whose stream opens again asks how the job it holds stands",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        worker <- taking everything
        job <- claimsOf stage worker Nothing >>= held stage
        drops stage
        quiet
        holdNow stage [with (("worker" .= Worker.workerId worker) : stopAsked) (standing 4 [])]
        opens stage
        atomically (Worker.withHeldJob job Worker.cancelled >>= check)
        payloadsOn stage "job:status-requested" >>= \asked -> equal "what it asks" asked [object ["jobId" .= ("job-1" :: Text)]]
    ),
    ( "a job its code goes on from without an end is failed, and the worker claims again",
      withStage [] $ \stage -> do
        let boom = userError "the work broke"
            leftAlone identity = endSaid identity "failed" ["error" .= ("The worker let go of the job without settling it" :: Text)]
        mapM_ (offer stage . aMark) ["job-1", "job-2"]
        claims <- claimingAt stage everything
        Worker.next claims (pure . either (const Nothing) (Just . nameOf)) >>= \name -> equal "the job" name (Just (Just "job-1"))
        broke <- try (Worker.next claims (\_ -> throwIO boom))
        equal "what it threw" (either Just (const Nothing) broke) (Just boom)
        awaitSent stage "job:settle" 2 >>= \ends -> equal "their ends" ends [leftAlone "job-1", leftAlone "job-2"]
        awaitSent stage "job:claim" 3 >>= \claimed -> equal "claims" (length claimed) 3
    ),
    ( "a job that was ended says nothing more when its code goes on",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        _ <- Worker.next claims (either (const (pure ())) (void . finish))
        quiet
        payloadsOn stage "job:settle" >>= \ends -> equal "its ends" (map (look ["outcome"]) ends) [Just "completed"]
    ),
    ( "a job is ended once",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        job <- claimingAt stage everything >>= held stage
        _ <- finish job
        again <- try (failing job "too late" Nothing Nothing)
        settledAlready "job:settle" again
        reported <- decoded (object ["percentage" .= (50 :: Integer)]) >>= try . Worker.withHeldJob job Worker.progress
        settledAlready "job:report-progress" reported
        payloadsOn stage "job:settle" >>= \ends -> equal "its ends" (length ends) 1
    ),
    ( "an end whose caller waits no longer is said all the same",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        refuse stage "job:settle" [nobodyConnected]
        job <- claimingAt stage everything >>= held stage
        withAsync (finish job) $ \ending -> awaitSent stage "job:settle" 1 >> cancel ending
        passing stage askAgainWait
        awaitSent stage "job:settle" 2 >>= \ends -> equal "what is said" (map (look ["outcome"]) ends) [Just "completed", Just "completed"]
        awaitSent stage "job:claim" 2 >>= \claimed -> equal "claims" (length claimed) 2
    )
  ]
  where
    itsId = object ["jobId" .= ("job-1" :: Text)]

-- | How the queue says that job-1 stands, at a revision.
standing :: Integer -> [(Key.Key, Value)] -> Value
standing revision more = with more (running "job-1" "mark" ["revision" .= revision] highlighting)

-- | That somebody asked for a stop.
stopAsked :: [(Key.Key, Value)]
stopAsked = ["cancelRequested" .= object ["by" .= ("did:web:kb.example:users:u" :: Text), "at" .= ("2026-01-01T00:00:05.000Z" :: Text)]]

-- | That a call of a job was refused, its attempt having been given its end.
settledAlready :: Text -> Either TransportError value -> IO ()
settledAlready saying outcome = case outcome of
  Left problem -> require ("the refusal is another's: " ++ show problem) (("already settled: it cannot say " <> saying) `Text.isInfixOf` transportErrorMessage problem)
  Right _ -> ioError (userError (Text.unpack saying ++ " was said of a job that was ended"))

-- ── A worker that stops ─────────────────────────────────────────────────

stops :: [(String, IO ())]
stops =
  [ ( "a worker that stops is listed as taking none, and gives back the job it holds",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2"]
        claims <- claimingAt stage [marks "highlighting"]
        job <- held stage claims
        Worker.stop claims
        listed <- drop 1 <$> payloadsOn stage "job:register-workers"
        equal "it is listed without the id it claims by" (map (\list -> (look ["number"] list, look ["workers"] list)) listed) [(Just (Number 2), Just (toJSON [object ["accepts" .= [marks "highlighting"]]]))]
        payloadsOn stage "job:settle" >>= \ends -> equal "its job's end" ends [givenBack "job-1"]
        given stage claims >>= id >>= require "the claiming has not ended" . isNothing
        -- The work went on, and learns the job is not its to end.
        try (failing job "too late" Nothing Nothing) >>= settledAlready "job:settle"
        quiet
        payloadsOn stage "job:claim" >>= \claimed -> equal "claims" (length claimed) 1
    ),
    ( "a worker whose claims were never read stops at once, and never claims",
      withStage [] $ \stage -> do
        claims <- claimingAt stage everything
        Worker.stop claims
        given stage claims >>= id >>= require "the claiming has not ended" . isNothing
        channelsSent stage >>= \sent' -> equal "sent" sent' []
    ),
    ( "a worker that stops while it claims gives back what it was given",
      withStage [Answered, AnsweredAfter 50] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        reading <- given stage claims
        _ <- awaitSent stage "job:claim" 1
        withAsync (Worker.stop claims) $ \stopping -> do
          _ <- awaitSent stage "job:register-workers" 2
          passing stage 50
          awaitSent stage "job:settle" 1 >>= \ends -> equal "its job's end" ends [givenBack "job-1"]
          wait stopping
        reading >>= require "the job was handed over all the same" . isNothing
    ),
    ( "a job nobody read is given back when its worker stops",
      withStage [] $ \stage -> do
        claims <- claimingAt stage everything
        first <- given stage claims
        _ <- awaitSent stage "job:claim" 1
        refuse stage "job:claim" [refusedWith "the queue could not be read"]
        announce stage (waiting "highlighting")
        _ <- first
        offer stage (aMark "job-1")
        announce stage (waiting "highlighting")
        _ <- awaitSent stage "job:claim" 3
        Worker.stop claims
        payloadsOn stage "job:settle" >>= \ends -> equal "its end" ends [givenBack "job-1"]
        given stage claims >>= id >>= require "the job was handed over all the same" . isNothing
    ),
    ( "a job that ends as its worker stops is not given back after it",
      withStage [Answered, Answered, AnsweredAfter 50] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        job <- held stage claims
        -- The list shows the job as held, and is answered once it is over.
        withAsync (Worker.stop claims) $ \stopping -> do
          _ <- awaitSent stage "job:register-workers" 2
          releasing job Nothing Nothing >>= require "its end was not taken" . jobReplyAccepted
          passing stage 50
          wait stopping
        quiet
        payloadsOn stage "job:settle" >>= \ends -> equal "its ends" ends [givenBack "job-1"]
    ),
    ( "an end a closed client could not say is said by the next the worker is given to",
      withStage [] $ \first -> do
        offer first (aMark "job-1")
        refuse first "job:settle" [nobodyConnected]
        worker <- taking everything
        claims <- claimsOf first worker Nothing
        job <- held first claims >>= asMark
        withAsync (found 9 >>= \result -> Worker.complete job result Nothing) $ \ending -> do
          _ <- awaitSent first "job:settle" 1
          Client.dispose (client first)
          waitCatch ending >>= \outcome -> equal "what its call is told" (either codeOf (const Nothing) outcome) (Just "bus.closed")
        given first claims >>= id >>= require "the claiming has not ended" . isNothing
        withStage [] $ \second -> do
          holdNow second [with ["worker" .= Worker.workerId worker] (aMark "job-1")]
          offer second (aMark "job-2")
          next' <- claimsOf second worker Nothing >>= held second
          equal "the job after it" (nameOf next') "job-2"
          channelsSent second >>= \order -> equal "the order" order ["job:register-workers", "job:settle", "job:claim"]
          payloadsOn second "job:settle" >>= \ends -> equal "the end" ends [endSaid "job-1" "completed" ["result" .= object ["found" .= (9 :: Integer)]]]
    ),
    ( "a worker given to another client is taken from the first, whose claims end",
      withStage [] $ \first -> withStage [] $ \second -> do
        offer first (aMark "job-1")
        worker <- taking everything
        claims <- claimsOf first worker Nothing
        job <- held first claims
        offer second (aMark "job-2")
        after <- claimsOf second worker Nothing
        holdNow second [with ["worker" .= Worker.workerId worker] (aMark "job-1")]
        reading <- given second after
        given first claims >>= id >>= require "the first client's claims go on" . isNothing
        _ <- awaitSent second "job:register-workers" 1
        payloadsOn second "job:claim" >>= \claimed -> equal "claims while the job is in hand" claimed []
        -- Its messages go by the client its worker is given to now.
        finish job >>= require "its end was not taken" . jobReplyAccepted
        payloadsOn first "job:settle" >>= \ends -> equal "ends said by the first" ends []
        reading >>= \handed -> equal "the job after it" (fmap (either (const Nothing) (Just . nameOf)) handed) (Just (Just "job-2"))
    )
  ]

-- ── A held job commits for itself ───────────────────────────────────────

-- | How long a sending of a commit waits, and how long after one failed it is
-- made again, in milliseconds.
quickCommit, quickAgain :: Integer
quickCommit = 60
quickAgain = 25

-- | A job held at a stage, its commits quick, with its claims, and the commit
-- of annotations of these ids.
committingAt :: Stage -> (Worker.Claims -> Worker.HeldJob MarkJobResult -> ([Text] -> IO ()) -> IO result) -> IO result
committingAt stage use = do
  offer stage (aMark "job-1")
  worker <- taking everything
  claims <- claimsOf stage worker (Just noOptions {claimOptionsMarkCommitTimeoutMs = Just quickCommit, claimOptionsMarkCommitAgainMs = Just quickAgain})
  job <- held stage claims >>= asMark
  on <- resource "res-1"
  use claims job (\ids -> mapM (decoded . annotated) ids >>= \annotations -> Worker.commit job on annotations Nothing)

-- | What befalls the answer to each sending of a commit.
withSendings :: [Meets] -> (Stage -> IO result) -> IO result
withSendings sendings = withStage ([Answered, Answered] ++ sendings)

commits :: [(Text, Code.BusRequestCode)] -> [(String, IO ())]
commits failures =
  [ ( "a commit is a request that cites the job, and is established when the record acknowledges it and not before",
      withSendings [AnsweredAfter 50] $ \stage -> do
        offer stage (aMark "job-1")
        job <- claimingAt stage everything >>= held stage >>= asMark
        -- A job commits on more than one resource: here, on one that is not its
        -- own.
        elsewhere <- resource "res-new"
        batch <- mapM (decoded . annotated) ["ann-1", "ann-2"]
        withAsync (Worker.commit job elsewhere batch Nothing) $ \committing -> do
          payloads <- awaitSent stage "mark:commit" 1
          equal "the commit" payloads [object ["resourceId" .= ("res-new" :: Text), "annotations" .= [annotated "ann-1", annotated "ann-2"], "jobId" .= ("job-1" :: Text), "attempt" .= (1 :: Integer)]]
          correlated <- map (busFrameCorrelationId . sentFrame) <$> sentOn stage "mark:commit"
          require "a commit is no request" (all isJust correlated)
          pass stage 49
          poll committing >>= require "it was established before the record acknowledged it" . isNothing
          pass stage 1
          wait committing
        payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 1
    ),
    ( "a batch of no annotations is no commit",
      withStage [] $ \stage -> committingAt stage $ \_ _ commit -> do
        commit []
        payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" sent' []
    ),
    ( "a commit the record refuses fails with the record's reason, and is not sent again",
      withStage [] $ \stage -> do
        refuse stage "mark:commit" [refusedWith "the record could not append"]
        committingAt stage $ \_ _ commit -> do
          outcome <- try (commit ["ann-1"])
          case outcome of
            Left (BusRequestError code message _) -> equal "why it failed" (code, message) (Code.BusRequestRejected, "the record could not append")
            Right () -> ioError (userError "a refused commit was established")
          pass stage (3 * quickCommit)
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 1
    ),
    ( "a commit nobody answers is sent again at once, as a request of its own",
      withSendings [Lost, Answered] $ \stage -> committingAt stage $ \_ _ commit ->
        withAsync (commit ["ann-1", "ann-2"]) $ \committing -> do
          _ <- awaitSent stage "mark:commit" 1
          passing stage quickCommit
          wait committing
          frames <- map sentFrame <$> sentOn stage "mark:commit"
          equal "sendings" (length frames) 2
          equal "each says the same" (Set.size (Set.fromList (map (show . busFramePayload) frames))) 1
          equal "each is a request of its own" (Set.size (Set.fromList (map busFrameCorrelationId frames))) 2
    ),
    ( "a commit nobody ever answers fails as its second sending did",
      withSendings [Lost, Lost] $ \stage -> committingAt stage $ \_ _ commit ->
        withAsync (commit ["ann-1"]) $ \committing -> do
          _ <- awaitSent stage "mark:commit" 1
          passing stage quickCommit
          _ <- awaitSent stage "mark:commit" 2
          passing stage quickCommit
          waitCatch committing >>= failsAs "bus.timeout"
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 2
    ),
    ( "a commit answered with what cannot be read is sent again once",
      forM_ [(1, Nothing), (2, Just "error")] $ \(unread, problem) -> withStage [] $ \stage -> do
        scriptUnreadable stage "mark:commit" unread
        committingAt stage $ \_ _ commit -> withAsync (commit ["ann-1"]) $ \committing -> do
          _ <- awaitSent stage "mark:commit" 1
          passing stage quickAgain
          outcome <- waitCatch committing
          maybe (either throwIO pure outcome) (`failsAs` outcome) problem
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 2
    ),
    ( "a commit is sent again after a failure the follow rule names, and after no other",
      do
        require "the follow rule names no failure a reply states" (any ((`elem` followed) . Code.busRequestCode . snd) failures)
        forM_ failures $ \(stated, code) -> withStage [] $ \stage -> do
          let again = Code.busRequestCode code `elem` followed
          refuse stage "mark:commit" [object ["message" .= ("refused" :: Text), "code" .= stated]]
          committingAt stage $ \_ _ commit -> withAsync (commit ["ann-1"]) $ \committing -> do
            _ <- awaitSent stage "mark:commit" 1
            if again then passing stage quickAgain >> wait committing else waitCatch committing >>= failsAs (Code.busRequestCode code)
            pass stage quickCommit
            payloadsOn stage "mark:commit" >>= \sent' -> equal ("sendings after " ++ Text.unpack stated) (length sent') (if again then 2 else 1)
    ),
    ( "a commit is over when its next sending would begin after its time",
      withStage [] $ \stage -> do
        refuse stage "mark:commit" (replicate 10 nobodyConnected)
        committingAt stage $ \_ _ commit -> withAsync (commit ["ann-1"]) $ \committing -> do
          -- Sent at 0, 25, 50, 75 and 100 of its 120 ms, and over at once then.
          forM_ [1 .. 4] $ \count -> awaitSent stage "mark:commit" count >> passing stage quickAgain
          waitCatch committing >>= failsAs "bus.peer-unavailable"
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 5
          Time.now (clock stage) >>= \now -> equal "when it was over" now (4 * quickAgain * 1000000)
    ),
    ( "a commit whose wait ends after its time is not sent again",
      withStage [] $ \stage -> do
        refuse stage "mark:commit" [nobodyConnected, nobodyConnected]
        committingAt stage $ \_ _ commit -> withAsync (commit ["ann-1"]) $ \committing -> do
          _ <- awaitSent stage "mark:commit" 1
          Time.awaitDue (clock stage) (quickAgain * 1000000)
          -- In one step, past the next sending and the commit's end.
          Time.leap (clock stage) (3 * quickCommit * 1000000)
          waitCatch committing >>= failsAs "bus.peer-unavailable"
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 1
    ),
    ( "a sending waits no longer than its commit's time",
      withSendings [Answered, Answered, Answered, Lost] $ \stage -> do
        refuse stage "mark:commit" (replicate 3 nobodyConnected)
        committingAt stage $ \_ _ commit -> withAsync (commit ["ann-1"]) $ \committing -> do
          forM_ [1 .. 3] $ \count -> awaitSent stage "mark:commit" count >> passing stage quickAgain
          -- The fourth is sent at 75 of its 120 ms, and is given what is left.
          _ <- awaitSent stage "mark:commit" 4
          passing stage (2 * quickCommit - 3 * quickAgain)
          waitCatch committing >>= failsAs "bus.timeout"
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 4
    ),
    ( "a commit that waits as its worker stops, or as its attempt is ended, fails as closed",
      -- It waits for an answer, and then between two sendings.
      forM_ [(Lost, []), (Answered, [nobodyConnected])] $ \(met, reasons) -> forM_ [\claims _ -> Worker.stop claims, \_ job -> void (Worker.release job Nothing Nothing)] $ \ending ->
        withSendings [met] $ \stage -> do
          refuse stage "mark:commit" reasons
          committingAt stage $ \claims job commit -> withAsync (commit ["ann-1"]) $ \committing -> do
            _ <- awaitSent stage "mark:commit" 1
            () <- ending claims job
            waitCatch committing >>= failsAs "bus.closed"
            Time.now (clock stage) >>= \now -> equal "how long it waited" now 0
            pass stage (3 * quickCommit)
            payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 1
            payloadsOn stage "job:settle" >>= \ends -> equal "its job's end" ends [givenBack "job-1"]
    ),
    ( "a commit abandoned between two sendings is not sent again, and its job is still held",
      withStage [] $ \stage -> do
        refuse stage "mark:commit" [nobodyConnected]
        committingAt stage $ \_ job commit -> do
          withAsync (commit ["ann-1"]) $ \committing -> awaitSent stage "mark:commit" 1 >> cancel committing
          pass stage (3 * quickCommit)
          payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" (length sent') 1
          atomically (Worker.settled job) >>= \over' -> equal "ended" over' False
    ),
    ( "a worker whose stream does not name the commit channels claims as any other, and its commit cannot be answered",
      Time.newTime >>= \time -> withStageAt time jobClaimChannels [] $ \stage -> committingAt stage $ \_ _ commit -> do
        try (commit ["ann-1"]) >>= failsAs "bus.unsubscribed"
        payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" sent' []
    ),
    ( "a job that was ended commits nothing",
      withStage [] $ \stage -> committingAt stage $ \claims _ commit -> do
        Worker.stop claims
        forM_ [["ann-1"], []] $ \batch -> try (commit batch) >>= settledAlready "mark:commit"
        payloadsOn stage "mark:commit" >>= \sent' -> equal "sendings" sent' []
    ),
    ( "a worker's stream names the replies of a commit for its commits",
      equal "the channels" (sort jobCommitChannels) ["mark:commit-failed", "mark:commit-ok"]
    )
  ]
  where
    failsAs code outcome = equal "what it fails as" (either codeOf (const (Just "established")) outcome) (Just code)

-- | The codes the shared follow rule sends a request again after.
followed :: [Text]
followed = map requestFailureCode (retryRulesFollowCodes (retryRulesFollow retryRules))

-- ── Vitals and the stall rule ───────────────────────────────────────────

vitals :: [(String, IO ())]
vitals =
  [ ( "vitals say what the worker heard, holds and has done",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- claimingAt stage everything
        Worker.vitals claims >>= \seen ->
          equal
            "before anything"
            seen
            WorkerVitals
              { workerVitalsLastQueuedEventAt = Nothing,
                workerVitalsLastClaimAt = Nothing,
                workerVitalsLastFinishedAt = Nothing,
                workerVitalsLastActivityAt = Nothing,
                workerVitalsActiveJob = Nothing,
                workerVitalsJobsCompleted = 0
              }
        job <- held stage claims
        holding' <- Worker.vitals claims
        active <- maybe (ioError (userError "a job is held, and none is said")) pure (workerVitalsActiveJob holding')
        equal "the job held" (toJSON (workerActiveJobJobId active), workerActiveJobType active) ("job-1", JobTypeMark)
        equal "since when" (Just (workerActiveJobSince active)) (workerVitalsLastClaimAt holding')
        equal "the last activity" (workerVitalsLastActivityAt holding') (workerVitalsLastClaimAt holding')
        equal "heard and finished" (workerVitalsLastQueuedEventAt holding', workerVitalsLastFinishedAt holding') (Nothing, Nothing)
        -- Every announcement of a job that waits is stamped, and no other is.
        announce stage (standing 3 [])
        quiet
        Worker.vitals claims >>= \seen -> equal "heard of a job that runs" (workerVitalsLastQueuedEventAt seen) Nothing
        announce stage (waiting "highlighting")
        quiet
        Worker.vitals claims >>= require "a job that waits is not stamped" . isJust . workerVitalsLastQueuedEventAt
        _ <- finish job
        done <- Worker.vitals claims
        equal "held and completed" (workerVitalsActiveJob done, workerVitalsJobsCompleted done) (Nothing, 1)
        require "the end is not stamped" (isJust (workerVitalsLastFinishedAt done))
        -- A failure stamps the finish and counts no completion.
        _ <- awaitSent stage "job:claim" 2
        offer stage (aMark "job-2")
        announce stage (waiting "highlighting")
        _ <- held stage claims >>= \next' -> failing next' "kaboom" Nothing Nothing
        Worker.vitals claims >>= \seen -> equal "completed after a failure" (workerVitalsJobsCompleted seen) 1
    )
  ]

-- | A worker's claims that find a job stalled after 400 ms, and look every 100.
watching :: Stage -> IO Worker.Claims
watching stage = taking everything >>= \worker -> claimsOf stage worker (Just noOptions {claimOptionsHeldJobStallMs = Just 400, claimOptionsHeldJobStallCheckMs = Just 100})

-- | The stalls said while an action runs and stops the worker, to their end.
stallsDuring :: Worker.Claims -> IO () -> IO [HeldJobStall]
stallsDuring claims action = do
  reads' <- newEmptyTMVarIO
  withAsync (Worker.stalled claims (\stalled -> atomically (putTMVar reads' ()) >> Stream.toList_ stalled)) $ \reader -> do
    atomically (takeTMVar reads')
    action
    Worker.stop claims
    wait reader

-- | Holds the next job past the stall threshold and the check after it, then
-- ends it.
holdSilent :: Stage -> Worker.Claims -> IO ()
holdSilent stage claims = held stage claims >>= \job -> pass stage 600 >> void (finish job)

stalls :: [(String, IO ())]
stalls =
  [ ( "a held job that shows no activity is stalled, and one that keeps reporting is not",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2"]
        claims <- watching stage
        said <- stallsDuring claims $ do
          job <- held stage claims
          forM_ [0 .. 9 :: Integer] $ \step -> pass stage 100 >> decoded (object ["percentage" .= step]) >>= Worker.withHeldJob job Worker.progress
          _ <- finish job
          holdSilent stage claims
        case said of
          [stall] -> do
            equal "the job" (toJSON (heldJobStallJobId stall), heldJobStallJobType stall, heldJobStallThresholdMs stall) ("job-2", JobTypeMark, 400)
            require "it was silent for no longer than the threshold" (heldJobStallSilentForMs stall > 400)
          _ -> ioError (userError ("one job was silent, and these stalls were said: " ++ show said))
    ),
    ( "a held job that only commits is not stalled",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- watching stage
        said <- stallsDuring claims $ do
          job <- held stage claims
          on <- resource "res-1"
          forM_ [0 .. 9 :: Integer] $ \step -> do
            pass stage 100
            annotation <- decoded (annotated ("ann-" <> Text.pack (show step)))
            Worker.withHeldJob job (\held' -> Worker.commit held' on [annotation] Nothing)
          void (finish job)
        equal "stalls" said []
    ),
    ( "a job whose end waits for its answer is never stalled",
      withStage [Answered, Answered, Lost] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- watching stage
        said <-
          stallsDuring claims $
            held stage claims >>= \job -> withAsync (finish job) $ \ending -> do
              _ <- awaitSent stage "job:settle" 1
              passing stage claimAnswer
              passing stage askAgainWait
              _ <- awaitSent stage "job:settle" 2
              void (wait ending)
        equal "stalls" said []
    ),
    ( "an idle worker is never stalled",
      withStage [] $ \stage -> do
        claims <- watching stage
        said <- stallsDuring claims $ given stage claims >> awaitSent stage "job:claim" 1 >> pass stage 5000
        equal "stalls" said []
    ),
    ( "a first reader of stalls hears the latest before it, and a later one only what follows",
      withStage [] $ \stage -> do
        let beyond = 5
            before = fromInteger errorsKeptForFirstReaderCount + beyond
            ids = ["job-" <> Text.pack (show serial) | serial <- [0 .. before]]
            named = map (toJSON . heldJobStallJobId)
        mapM_ (offer stage . aMark) ids
        claims <- watching stage
        -- Each is stalled while nobody reads the stalls.
        replicateM_ before (holdSilent stage claims)
        first <- newEmptyTMVarIO
        later <- newEmptyTMVarIO
        withAsync (Worker.stalled claims (\stalled -> atomically (putTMVar first ()) >> Stream.toList_ stalled)) $ \reader -> do
          atomically (takeTMVar first)
          withAsync (Worker.stalled claims (\stalled -> atomically (putTMVar later ()) >> Stream.toList_ stalled)) $ \second -> do
            atomically (takeTMVar later)
            holdSilent stage claims
            Worker.stop claims
            wait reader >>= \said -> equal "the first" (named said) (map String (drop beyond ids))
            wait second >>= \said -> equal "the later one" (named said) (map String (drop before ids))
    ),
    ( "a first reader of stalls who comes after the claiming has ended hears nothing",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        claims <- watching stage
        holdSilent stage claims
        Worker.stop claims
        Worker.stalled claims Stream.toList_ >>= \said -> equal "stalls" said []
    )
  ]

-- ── The worker suite's jobs ─────────────────────────────────────────────

-- | The cases of protocol/conformance/worker/cases whose worker does a job of
-- each kind to its end: a mark job, and a yield job of a resource and of a
-- text. Each is read here and run as its worker driver runs it, over a stand-in
-- that keeps the answers: a held job is described by its params as its verb's
-- schema reads them, without the resource the dispatcher adds (WORKER-CONTRACT
-- R3), and says on the wire what the case states.
eachKind :: FilePath -> IO ()
eachKind protocol = do
  suite <- ProtocolData.workerSuite protocol
  kinds <- forM ["lifecycle", "resource-job", "text-job"] $ \name ->
    maybe (ioError (userError ("the worker suite has no " ++ Text.unpack name ++ " case"))) (doneAsStated (Text.unpack name) . ProtocolData.corpusCaseJson) (find ((== name) . ProtocolData.corpusCaseName) suite)
  equal "what each yields" kinds [Nothing, Just "resource", Just "anchored-text"]

-- | Does the job of a case as the case has it: what it yields.
doneAsStated :: String -> Value -> IO (Maybe Value)
doneAsStated name stated = withStage [] $ \stage -> do
  steps <- case look ["steps"] stated of
    Just (Array values) -> pure (toList values)
    _ -> ioError (userError (name ++ " states no steps"))
  -- What the suite binds before a case begins, and the worker's id.
  let names = KM.fromList [("r1", "res-1"), ("client", "did:web:kb.example:users:u"), ("worker", "a worker")]
      resolve :: Value -> IO Value
      resolve value = case value of
        Object fields
          | Just (String key) <- KM.lookup "$var" fields -> maybe (ioError (userError (name ++ " binds $" ++ Text.unpack key ++ " nowhere"))) pure (KM.lookup (Key.fromText key) names)
          | otherwise -> Object <$> traverse resolve fields
        Array values -> Array <$> traverse resolve values
        _ -> pure value
      argument path step = maybe (ioError (userError (name ++ "'s step states no " ++ show path))) resolve (look path step)
      jobIn cell = readTVarIO cell >>= maybe (ioError (userError (name ++ " does a job before it holds one"))) pure
      instrumentOf step = traverse decoded (look ["with", "instrument"] step)
  claims <- newTVarIO Nothing
  job <- newTVarIO Nothing
  yielded <- newTVarIO Nothing
  expected <- fmap (concat . reverse) . (\fold' -> foldM fold' [] steps) $ \before step -> do
    case (look ["driver"] step, look ["backend"] step, look ["with", "channel"] step) of
      (Just "claim", _, _) -> do
        accepts <- argument ["with", "accepts"] step >>= decoded :: IO [Value]
        claimingAt stage accepts >>= atomically . writeTVar claims . Just
      (_, Just "emit", Just "job:claimed") -> do
        argument ["with", "payload", "response"] step >>= offerReply stage
        begun <- readTVarIO claims >>= maybe (ioError (userError (name ++ " hands over a job before anybody claims"))) pure
        held stage begun >>= atomically . writeTVar job . Just
      (Just "progress", _, _) -> jobIn job >>= \some -> argument ["with"] step >>= decoded >>= Worker.withHeldJob some Worker.progress
      (Just "checkpoint", _, _) -> jobIn job >>= \some -> argument ["with"] step >>= decoded >>= Worker.withHeldJob some Worker.checkpoint
      (Just "complete", _, _) -> do
        some <- jobIn job
        instrument <- instrumentOf step
        result <- argument ["with", "result"] step
        reply <- case some of
          Worker.HeldMark held' -> decoded result >>= \made -> Worker.complete held' made instrument
          Worker.HeldYield held' -> decoded result >>= \made -> Worker.complete held' made instrument
        require (name ++ ": its completion was not taken") (jobReplyAccepted reply)
      (Just "fail", _, _) -> do
        some <- jobIn job
        instrument <- instrumentOf step
        problem <- argument ["with", "error"] step >>= decoded
        kind <- traverse decoded (look ["with", "failureClass"] step)
        reply <- failing some problem (Just JobFailure {jobFailureCompletedUnits = Nothing, jobFailureUnitCursors = Nothing, jobFailureFailureClass = kind}) instrument
        require (name ++ ": its failure was not taken") (jobReplyAccepted reply)
      _ -> pure ()
    forM_ (look ["claimed", "description"] step) $ \_ -> do
      some <- jobIn job
      description <- argument ["claimed", "description"] step
      let describes = case some of
            Worker.HeldMark held' -> case Worker.description held' of Worker.MarkDescription params -> toJSON params
            Worker.HeldYield held' -> case Worker.description held' of Worker.YieldDescription params -> toJSON params
      equal (name ++ ": what the held job describes") describes description
      atomically (writeTVar yielded (look ["yields"] describes))
    -- What the job says is its payload: the body's other members are bound as
    -- the wire carries them, which no job decides.
    case look ["body", "channel"] step of
      Just (String channel) | channel `elem` ["job:report-progress", "job:checkpoint", "job:settle"] -> (\payload -> [(channel, payload)] : before) <$> argument ["body", "payload"] step
      _ -> pure before
  require (name ++ " does not say how its job goes and ends") (length expected > 1)
  saidOf stage >>= \said -> equal (name ++ ": what it said") said expected
  readTVarIO yielded

-- ── The stall subjects of the shared clock table ────────────────────────

heldClockCases :: FilePath -> IO [ClientClockCasesSubject]
heldClockCases protocol = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectHeldJobStall] $ \time _ -> do
    -- The scenario outlives this action, and is closed by its own.
    ready <- newEmptyTMVarIO
    over' <- newEmptyTMVarIO
    counted' <- newTVarIO 0
    staged <- async . withStageAt time channelNames [] $ \stage -> do
      offer stage (aMark "job-1")
      claims <- claimingAt stage everything
      job <- held stage claims
      withAsync (Worker.stalled claims (Stream.mapM_ (\_ -> atomically (modifyTVar' counted' (+ 1))))) $ \_ -> do
        atomically (putTMVar ready job)
        atomically (takeTMVar over')
    job <- atomically (takeTMVar ready)
    report <- decoded (object ["percentage" .= (1 :: Integer)])
    pure
      ( Scenario
          (Worker.withHeldJob job (`Worker.progress` report))
          (readTVarIO counted')
          (atomically (putTMVar over' ()) >> wait staged)
      )
