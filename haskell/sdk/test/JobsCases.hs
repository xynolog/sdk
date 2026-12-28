{-# LANGUAGE OverloadedStrings #-}

module JobsCases (jobsCases) where

import Control.Concurrent.Async (wait, withAsync)
import Control.Concurrent.STM
import Control.Exception (bracket)
import Control.Monad (unless)
import ControlledTime qualified as Time
import Data.Aeson (Value (..))
import Data.Maybe (isJust, isNothing)
import Data.Set qualified as Set
import Data.Text qualified as Text
import Streaming.Prelude qualified as Stream
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Job qualified as Job
import Xynolog.State.Jobs qualified as Jobs
import Xynolog.StateValue qualified as State
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

data Answer = NoJobs | OneJob | Unavailable

-- | A client whose listings of jobs are answered as the test says, and kept
-- unanswered until it does, on a clock only the test moves.
data Rig = Rig
  { client :: Client.Client,
    input :: Transport.TransportInput,
    time :: Time.ControlledTime,
    asked :: TVar [BusFrame],
    answer :: TVar (Maybe Answer)
  }

withRig :: String -> Settings.ClientTiming -> (Rig -> IO ()) -> IO ()
withRig what timing action = Time.failingIfHung what (bracket (newRig timing) (Client.dispose . client) action)

newRig :: Settings.ClientTiming -> IO Rig
newRig timing = do
  clock <- Time.newTime
  requests <- newTVarIO []
  answers <- newTVarIO Nothing
  ids <- newTVarIO (0 :: Integer)
  inputCell <- newEmptyTMVarIO
  let options =
        Bus.BusOptions
          (Time.now clock)
          (Time.waitUntil clock)
          (atomically $ do modifyTVar' ids (+ 1); Text.pack . show <$> readTVar ids)
      send frame = do
        atomically (modifyTVar' requests (++ [frame]))
        source <- atomically (readTMVar inputCell)
        readTVarIO answers >>= mapM_ (reply source frame)
        pure Nothing
      unexpected :: IO value
      unexpected = ioError (userError "unexpected content call in a jobs unit test")
      contents =
        Content.ContentTransport
          (\_ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ _ _ _ -> unexpected)
          (\_ _ -> unexpected)
          (\_ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ _ -> unexpected)
          (pure ())
  (carrier, source) <- Transport.newTransport (Transport.TransportOptions "local://jobs" (Set.fromList Channel.channelNames) send (pure ()))
  atomically (putTMVar inputCell source)
  owned <- Client.newClient carrier contents Nothing options timing Settings.protocolTransportTiming Nothing
  pure (Rig owned source clock requests answers)

reply :: Transport.TransportInput -> BusFrame -> Answer -> IO ()
reply source request said = case said of
  NoJobs -> listed []
  OneJob -> pending >>= \job -> listed [JobJobPending job]
  Unavailable -> give Channel.JobListFailed (CommandError {commandErrorCode = Just CommandErrorCodePeerUnavailable, commandErrorDetails = Nothing, commandErrorMessage = "nothing answers"})
  where
    listed jobs = give Channel.JobListResult (JobListResult (JobListResponse {jobListResponseJobs = jobs, jobListResponseTotal = toInteger (length jobs), jobListResponseLimit = 200, jobListResponseNext = Nothing}))
    give :: Channel.Channel scope payload -> payload -> IO ()
    give channel payload = receive source channel (busFrameCorrelationId request) payload

receive :: Transport.TransportInput -> Channel.Channel scope payload -> Maybe Text.Text -> payload -> IO ()
receive source channel correlation payload = case Channel.encodePayload channel payload of
  Object fields -> Transport.receive source (BusFrame (Channel.channelName channel) correlation (BusFramePayload fields) Nothing)
  _ -> ioError (userError "a jobs unit test's payload is not an object")

pending :: IO JobPending
pending = do
  identity <- named mkJobId "job-1"
  resource <- named mkResourceId "res-1"
  user <- named mkUserId "did:web:example.org:users:alice"
  pure
    ( JobPending
        { jobPendingStatus = JobPendingStatusPending,
          jobPendingMetadata = JobMetadata {jobMetadataId = identity, jobMetadataType = JobTypeMark, jobMetadataUserId = user, jobMetadataCreated = "2026-10-01T00:00:00.000Z", jobMetadataRevision = 1, jobMetadataRetryCount = 0, jobMetadataMaxRetries = 1, jobMetadataCompletedUnits = Nothing, jobMetadataUnitCursors = Nothing, jobMetadataRule = Nothing, jobMetadataAskedOf = Nothing},
          jobPendingParams = JobParams {jobParamsResourceId = resource, jobParamsAnnotationId = Nothing, jobParamsSchema = Nothing, jobParamsAdditionalProperties = mempty},
          jobPendingLastAttempt = Nothing
        }
    )
  where
    named make text = either (ioError . userError) pure (make text)

open, reopen :: Rig -> IO ()
open rig = mapM_ (Transport.setState (input rig)) [Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen]
reopen rig = Transport.setState (input rig) Transport.ConnectionStateReconnecting >> open rig

says :: Rig -> Answer -> IO ()
says rig = atomically . writeTVar (answer rig) . Just

pass :: Rig -> Integer -> IO ()
pass rig milliseconds = Time.advance (time rig) (milliseconds * 1000000)

listings :: Rig -> IO Int
listings rig = Time.settle >> length <$> readTVarIO (asked rig)

held :: Jobs.JobsStateUnit -> IO JobsState
held unit = Time.settle >> atomically (State.current (Jobs.state unit))

-- | A client's own timing, which is not the protocol's.
patient :: Settings.ClientTiming
patient = Settings.protocolClientTiming {Settings.jobAskAgainMs = 17000}

-- | What the shared cases do not state of a unit of jobs: the end of its state
-- and its work, its making while the stream is down, and whose timing it waits
-- by.
jobsCases :: IO ()
jobsCases = do
  withRig "a jobs unit's disposal" Settings.protocolClientTiming $ \rig -> do
    rig `says` NoJobs
    open rig
    unit <- Jobs.newJobsStateUnit (client rig) Nothing
    withAsync (State.watch (Jobs.state unit) Stream.toList_) $ \reading -> do
      before <- held unit
      require "a jobs unit did not list the jobs" (jobsStateIsListed before)
      Jobs.dispose unit
      Jobs.dispose unit
      seen <- wait reading
      require "a disposed jobs unit's state did not end at its last value" (jobsStateIsListed (last seen))
    job <- pending
    receive (input rig) Channel.JobAnnounce Nothing (JobAnnouncement {jobAnnouncementUserId = Nothing, jobAnnouncementJobId = jobMetadataId (jobPendingMetadata job), jobAnnouncementJob = Just (JobJobPending job)})
    reopen rig
    after <- held unit
    count <- listings rig
    require "a disposed jobs unit took an announcement or listed again" (null (jobsStateJobs after) && count == 1)
    page <- Job.list (Client.job (client rig)) (JobListRequest {jobListRequestResourceId = Nothing, jobListRequestAfter = Nothing, jobListRequestLimit = 200})
    require "a disposed jobs unit ended its client" (jobListResponseLimit page == 200)

  withRig "a jobs unit's disposal while it lists" Settings.protocolClientTiming $ \rig -> do
    open rig
    unit <- Jobs.newJobsStateUnit (client rig) Nothing
    count <- listings rig
    require "a jobs unit did not ask for the jobs" (count == 1)
    Jobs.dispose unit
    readTVarIO (asked rig) >>= mapM_ (\request -> reply (input rig) request OneJob)
    after <- held unit
    require "a disposed jobs unit read an answer" (null (jobsStateJobs after) && not (jobsStateIsListed after))

  withRig "a jobs unit's disposal while it waits" patient $ \rig -> do
    rig `says` Unavailable
    open rig
    unit <- Jobs.newJobsStateUnit (client rig) Nothing
    before <- held unit
    require "a jobs unit did not say why its listing failed" (isJust (jobsStateFailure before))
    Jobs.dispose unit
    pass rig 17000
    count <- listings rig
    require "a disposed jobs unit waited to list again" (count == 1)

  withRig "a jobs unit made while the stream is down" Settings.protocolClientTiming $ \rig -> do
    rig `says` NoJobs
    unit <- Jobs.newJobsStateUnit (client rig) Nothing
    before <- listings rig
    open rig
    after <- listings rig
    require "a jobs unit made while the stream was down did not list once it opened" (before == 0 && after == 1)
    jobs <- held unit
    require "a jobs unit made while the stream was down has not listed the jobs" (jobsStateIsListed jobs)
    Jobs.dispose unit

  withRig "a jobs unit's wait" patient $ \rig -> do
    rig `says` Unavailable
    open rig
    unit <- Jobs.newJobsStateUnit (client rig) Nothing
    pass rig 16999
    before <- listings rig
    pass rig 1
    after <- listings rig
    require "a jobs unit did not wait its client's own jobAskAgainMs to list again" (before == 1 && after == 2)
    Jobs.dispose unit

  withRig "a jobs unit whose stream opens again" patient $ \rig -> do
    rig `says` Unavailable
    open rig
    unit <- Jobs.newJobsStateUnit (client rig) Nothing
    pass rig 1000
    rig `says` NoJobs
    reopen rig
    jobs <- held unit
    count <- listings rig
    require "a stream that opened again did not end a jobs unit's wait" (count == 2 && jobsStateIsListed jobs && isNothing (jobsStateFailure jobs))
    pass rig 60000
    later <- listings rig
    require "a jobs unit listed again when the wait it gave up would have run out" (later == 2)
    Jobs.dispose unit
  putStrLn "PASS a jobs unit's disposal, its making while the stream is down, and its wait by its client's own timing"
