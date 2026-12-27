{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | Following a job (protocol/contract/JOBS.md § Following a job), through the
-- methods that delegate one: 'Mark.delegate', 'Yield.delegate' and
-- 'Yield.delegateAnchoredText'.
module DelegationCases (delegationCases) where

import Control.Concurrent.Async (Async, async, cancel, poll, wait, waitCatch, withAsync)
import Control.Concurrent.STM
import Control.Exception (SomeException, fromException, try)
import Control.Monad (forM_)
import ControlledTime qualified as Time
import Data.Aeson (Value (..), object, toJSON, (.=))
import Data.Aeson.Types (Pair)
import Data.Maybe (isJust, isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import JobStage
import Streaming.Prelude qualified as Stream
import Xynolog.Channels (channelNames)
import Xynolog.Client qualified as Client
import Xynolog.Delegation qualified as Delegation
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Mark qualified as Mark
import Xynolog.Running qualified as Running
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.Yield qualified as Yield

delegationCases :: IO ()
delegationCases = namedCases "following a job" cases

type Followed = Running.Running Job JobComplete

-- | A job of res-1 as the queue has it in a state, at a revision, with more of
-- its members.
asQueued :: Text -> Text -> Integer -> [Pair] -> Value
asQueued identity status revision more =
  with more . with byState $
    object
      [ "status" .= status,
        "metadata"
          .= object
            [ "id" .= identity,
              "type" .= ("mark" :: Text),
              "userId" .= alice,
              "created" .= ("2026-10-01T00:00:00.000Z" :: Text),
              "revision" .= revision,
              "retryCount" .= (0 :: Integer),
              "maxRetries" .= (1 :: Integer)
            ],
        "params" .= with ["resourceId" .= ("res-1" :: Text)] highlighting
      ]
  where
    alice = "did:web:kb.example.org:users:alice" :: Text
    begun = ["attempt" .= (1 :: Integer), "holder" .= bob, "startedAt" .= ("2026-10-01T00:00:01.000Z" :: Text), "progress" .= object []]
    over' = ["completedAt" .= ("2026-10-01T00:00:05.000Z" :: Text)]
    byState = case status of
      "running" -> begun ++ ["heardAt" .= ("2026-10-01T00:00:02.000Z" :: Text)]
      "complete" -> begun ++ over'
      "failed" -> begun ++ over' ++ ["error" .= ("the model refused" :: Text)]
      "cancelled" -> over' ++ ["cancelRequested" .= object ["by" .= alice, "at" .= ("2026-10-01T00:00:04.000Z" :: Text)]]
      _ -> []

bob :: Text
bob = "did:web:kb.example.org:users:bob"

-- | job-1 as the queue has it.
job :: Text -> Integer -> Value
job status revision = asQueued "job-1" status revision []

-- | A client whose creation of a job is answered with job-1, and whose asks for
-- its status with each of these, and what befalls each answer.
following :: [Meets] -> [Value] -> (Stage -> IO result) -> IO result
following schedule statuses use = withStage schedule $ \stage -> answers stage statuses >> use stage

answers :: Stage -> [Value] -> IO ()
answers stage statuses = script stage "job:create" [job "pending" 1] >> script stage "job:status-requested" statuses

-- | A highlighting of res-1, asked for.
asks :: Stage -> IO Followed
asks stage = do
  resource <- decoded "res-1"
  params <- decoded highlighting
  Mark.delegate (Client.mark (client stage)) resource params Nothing

-- | What a follower gave, in order, and how it ended.
type Told = ([Job], Either SomeException JobComplete)

-- | Follows a job in a thread of its own, for as long as an action runs.
collecting :: Followed -> (Async Told -> TVar [Job] -> IO result) -> IO result
collecting running' use = do
  given' <- newTVarIO []
  withAsync
    ( do
        outcome <- try (Running.withReports running' (Stream.mapM_ (\copy -> atomically (modifyTVar' given' (++ [copy])))))
        (,) <$> readTVarIO given' <*> pure outcome
    )
    (`use` given')

-- | Each copy given, as its state and its revision, and the code its follower
-- failed with.
said :: Told -> [Text]
said (copies, outcome) = map copyOf copies ++ either (pure . maybe "no failure of a follower's" delegationFailureCode . Delegation.delegationFailureOf) (const []) outcome

copyOf :: Job -> Text
copyOf copy = case (look ["status"] (toJSON copy), look ["metadata", "revision"] (toJSON copy)) of
  (Just (String status), Just revision) -> status <> " " <> Text.pack (show (revisionOf revision))
  other -> Text.pack (show other)
  where
    revisionOf value = case value of Number number -> truncate number; _ -> -1 :: Integer

asked :: Stage -> Text -> IO Int
asked stage name = length <$> payloadsOn stage name

-- | How the queue refuses an ask for a job it does not have.
noSuchJob :: Value
noSuchJob = object ["code" .= ("not-found" :: Text), "message" .= ("no such job: its record was deleted" :: Text)]

askAgainWait :: Integer
askAgainWait = Settings.jobAskAgainMs Settings.protocolClientTiming

cases :: [(String, IO ())]
cases =
  [ ( "a delegation asks for nothing before it is followed, and is followed once",
      following [] [] $ \stage -> do
        running' <- asks stage
        quiet
        channelsSent stage >>= \sent' -> equal "sent before it is followed" sent' []
        collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          announce stage (job "complete" 2)
          _ <- wait follower
          twice <- try (Running.await running')
          equal "followed again" (either Just (const Nothing) twice) (Just Running.AlreadyConsumed)
          asked stage "job:create" >>= \count -> equal "jobs asked for" count 1
    ),
    ( "a follower gives the job at each change, and ends with it",
      following [] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          let held' = asQueued "job-1" "running" 3 ["progress" .= object ["percentage" .= (40 :: Integer)]]
              complete = asQueued "job-1" "complete" 4 ["result" .= object ["found" .= (3 :: Integer)], "made" .= object ["annotations" .= (2 :: Integer)]]
          announce stage (job "running" 2)
          announce stage held'
          announce stage complete
          -- Once it has ended, nothing more is given.
          announce stage (job "running" 5)
          told <- wait follower
          equal "what it gave" (said told) ["pending 1", "running 2", "running 3", "complete 4"]
          equal "a copy is given as the queue announced it" (map toJSON (take 1 (drop 2 (fst told)))) [held']
          equal "its result is the job that is complete" (either (const Null) toJSON (snd told)) complete
    ),
    ( "awaited, a delegation gives the job once it is complete",
      following [] [] $ \stage ->
        asks stage >>= \running' -> withAsync (Running.await running') $ \follower -> do
          _ <- awaitSent stage "job:create" 1
          announce stage (job "running" 2)
          quiet
          poll follower >>= require "it ended before the job did" . isNothing
          announce stage (job "complete" 3)
          wait follower >>= \done -> equal "the job" (toJSON done) (job "complete" 3)
    ),
    ( "each delegation asks for a job of its own, and of whom it is told",
      withStage (replicate 5 Lost) $ \stage -> do
        let linking = object ["motivation" .= ("linking" :: Text), "entityTypes" .= ["Person" :: Text], "includeDescriptiveReferences" .= True]
            reading = object ["yields" .= ("anchored-text" :: Text), "mediaType" .= ("application/pdf" :: Text)]
            writing = with ["context" .= gathered (object ["kind" .= ("resource" :: Text), "resource" .= described "res-1"])] generation
            marking = object ["jobType" .= ("mark" :: Text), "resourceId" .= ("res-1" :: Text), "params" .= linking]
        script stage "job:create" (replicate 5 (job "pending" 1))
        first <- decoded "res-1"
        second <- decoded "res-2"
        person <- decoded (String bob)
        params <- decoded linking
        delegations <-
          (++)
            <$> mapM (Mark.delegate (Client.mark (client stage)) first params) [Nothing, Nothing, Just person]
            <*> sequence
              [ decoded reading >>= \text -> Yield.delegateAnchoredText (Client.yield (client stage)) second text (Just person),
                decoded writing >>= \resource -> Yield.delegate (Client.yield (client stage)) resource Nothing
              ]
        followers <- traverse' delegations $ \(count, running') -> async (Running.await running') <* awaitSent stage "job:create" count
        created <- payloadsOn stage "job:create"
        mapM_ cancel followers
        require "a creation names no key" (all (isJust . look ["key"]) created)
        equal "each has a key of its own" (Set.size (Set.fromList (map (show . look ["key"]) created))) 5
        equal
          "what each asks for"
          (map (without "key") created)
          [ object ["job" .= marking],
            object ["job" .= marking],
            object ["job" .= marking, "askedOf" .= bob],
            object ["job" .= object ["jobType" .= ("yield" :: Text), "resourceId" .= ("res-2" :: Text), "params" .= reading], "askedOf" .= bob],
            object ["job" .= object ["jobType" .= ("yield" :: Text), "params" .= writing]]
          ]
    ),
    ( "what is announced before the answer that names the job is given after it",
      following [AnsweredAfter 1000] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          announce stage (asQueued "job-2" "complete" 9 [])
          announce stage (job "running" 2)
          announce stage (job "complete" 3)
          passing stage 1000
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "running 2", "complete 3"]
    ),
    ( "a copy no later than the last, and one of another job, are not given",
      following [] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          mapM_ (announce stage) [job "running" 3, job "running" 2, job "cancelled" 3, asQueued "job-2" "failed" 9 [], job "complete" 4]
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "running 3", "complete 4"]
    ),
    ( "a job that failed is given, and then its follower fails with its error",
      following [] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          announce stage (asQueued "job-1" "failed" 3 ["error" .= ("the worker gave up" :: Text), "failureClass" .= ("transient" :: Text)])
          told <- wait follower
          equal "what it gave" (said told) ["pending 1", "failed 3", "job.failed"]
          identity <- decoded "job-1"
          equal "why" (either fromException (const Nothing) (snd told)) (Just (Delegation.JobError Code.JobFailed identity "the worker gave up" (Just FailureClassTransient)))
    ),
    ( "a job that was cancelled is given, and then its follower fails",
      following [] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          announce stage (job "cancelled" 2)
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "cancelled 2", "job.cancelled"]
    ),
    ( "an attempt that failed and is tried again is no end",
      following [] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          _ <- awaitSent stage "job:create" 1
          let over' = ["lastAttempt" .= object ["attempt" .= (1 :: Integer), "holder" .= bob, "endedAt" .= ("2026-10-01T00:00:20.000Z" :: Text), "error" .= ("busy" :: Text), "failureClass" .= ("transient" :: Text)]]
          mapM_ (announce stage) [job "running" 2, asQueued "job-1" "pending" 3 over', job "running" 4, job "complete" 5]
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "running 2", "pending 3", "running 4", "complete 5"]
    ),
    ( "a follower waits for as long as its job does, and asks for nothing",
      -- Whoever has a job may need days for it, and one that waits may wait as
      -- long for somebody to take it.
      following [] [] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower _ -> do
          let month = 30 * 24 * 3600 * 1000
          _ <- awaitSent stage "job:create" 1
          pass stage month
          announce stage (job "running" 2)
          pass stage month
          channelsSent stage >>= \sent' -> equal "sent" sent' ["job:create"]
          announce stage (job "complete" 3)
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "running 2", "complete 3"]
    ),
    ( "a refused announcement has the status asked for once the job is named",
      following [AnsweredAfter 1000, AnsweredAfter 1000] [job "running" 2, job "complete" 3] $ \stage ->
        asks stage >>= \running' -> collecting running' $ \follower given' -> do
          _ <- awaitSent stage "job:create" 1
          refuseAnnouncement stage
          refuseAnnouncement stage
          quiet
          asked stage "job:status-requested" >>= \count -> equal "asks before the job is named" count 0
          passing stage 1000
          awaitSent stage "job:status-requested" 1 >>= \asks' -> equal "the ask" asks' [object ["jobId" .= ("job-1" :: Text)]]
          passing stage 1000
          atomically (readTVar given' >>= check . (== 2) . length)
          refuseAnnouncement stage
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "running 2", "complete 3"]
          asked stage "job:status-requested" >>= \count -> equal "asks" count 2
    ),
    ( "an ask that fails with a code the follow rule names is made again after the client's wait",
      Time.newTime >>= \time -> withStageTimed (Settings.protocolClientTiming {Settings.jobAskAgainMs = 17000}) time channelNames [] $ \stage -> do
        answers stage [job "complete" 3]
        refuse stage "job:status-requested" [object ["code" .= ("peer-unavailable" :: Text), "message" .= ("the queue is not connected yet" :: Text)]]
        running' <- asks stage
        collecting running' $ \follower given' -> do
          atomically (readTVar given' >>= check . not . null)
          reopen stage
          _ <- awaitSent stage "job:status-requested" 1
          passing stage 17000
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "complete 3"]
          asked stage "job:status-requested" >>= \count -> equal "asks" count 2
    ),
    ( "an ask that fails with any other code ends the follower with it, and not the job",
      following [] [] $ \stage -> do
        refuse stage "job:status-requested" [noSuchJob]
        running' <- asks stage
        collecting running' $ \follower given' -> do
          atomically (readTVar given' >>= check . not . null)
          reopen stage
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "bus.not-found"]
          pass stage askAgainWait
          channelsSent stage >>= \sent' -> equal "sent" sent' ["job:create", "job:status-requested"]
    ),
    ( "the queue letting go of the job has its status asked for, which ends the follower",
      following [] [] $ \stage -> do
        refuse stage "job:status-requested" [noSuchJob]
        running' <- asks stage
        collecting running' $ \follower given' -> do
          atomically (readTVar given' >>= check . not . null)
          relay stage (object ["jobId" .= ("job-2" :: Text)])
          quiet
          asked stage "job:status-requested" >>= \count -> equal "asks for another's" count 0
          relay stage (object ["jobId" .= ("job-1" :: Text)])
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "bus.not-found"]
    ),
    ( "a drop that is over at once has the status asked for, and the stream's first opening does not",
      forM_ [True, False] $ \open -> following [] [job "running" 2, job "complete" 3] $ \stage -> do
        if open then pure () else drops stage
        running' <- asks stage
        collecting running' $ \follower given' -> do
          if open
            then pure ()
            else do
              quiet
              asked stage "job:create" >>= \count -> equal "asked for before the stream is open" count 0
              Transport.setState (input stage) Transport.ConnectionStateOpen
          atomically (readTVar given' >>= check . not . null)
          quiet
          asked stage "job:status-requested" >>= \count -> equal "asks at the opening its creation waited for" count 0
          reopen stage
          atomically (readTVar given' >>= check . (== 2) . length)
          payloadsOn stage "job:status-requested" >>= \asks' -> equal "asks after a drop" asks' [object ["jobId" .= ("job-1" :: Text)]]
          reopen stage
          wait follower >>= \told -> equal "what it gave" (said told) ["pending 1", "running 2", "complete 3"]
    ),
    ( "a follower let go of asks nothing more, and leaves no answer awaited",
      -- The ask for the job's status is refused for now: the refusal is lost, or
      -- it arrives and the follower waits to ask again.
      forM_ [Lost, Answered] $ \met -> following [Answered, met] [] $ \stage -> do
        refuse stage "job:status-requested" [nobodyConnected]
        running' <- asks stage
        collecting running' $ \follower given' -> do
          atomically (readTVar given' >>= check . not . null)
          reopen stage
          _ <- awaitSent stage "job:status-requested" 1
          cancel follower
        (_, _, awaited, _) <- atomically (Transport.subscriptions (input stage))
        equal "answers awaited" awaited []
        reopen stage
        pass stage (3600 * 1000)
        channelsSent stage >>= \sent' -> equal "sent" sent' ["job:create", "job:status-requested"]
    ),
    ( "a job that could not be asked for ends its follower with the request's failure",
      withStage [] $ \stage -> do
        refuse stage "job:create" [object ["message" .= ("you may not ask for one" :: Text)]]
        running' <- asks stage
        collecting running' $ \follower _ -> wait follower >>= \told -> equal "what it gave" (said told) ["bus.rejected"]
    ),
    ( "a client that closes ends its followers, one that waits for its job's name among them",
      forM_ [[], [Lost]] $ \schedule -> following schedule [] $ \stage -> do
        running' <- asks stage
        withAsync (Running.await running') $ \follower -> do
          _ <- awaitSent stage "job:create" 1
          Client.dispose (client stage)
          waitCatch follower >>= \outcome -> equal "how it ended" (either Delegation.delegationFailureOf (const Nothing) outcome) (Just (DelegationFailureCodeBusRequest Code.BusRequestClosed))
          channelsSent stage >>= \sent' -> equal "sent" sent' ["job:create"]
    )
  ]
  where
    traverse' items act = mapM act (zip [1 ..] items)
