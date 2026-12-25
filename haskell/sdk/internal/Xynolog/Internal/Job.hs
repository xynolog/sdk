{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Job (JobNamespace, newJob, queued, progress, complete, fail, conclude, announce, status, pollUntilComplete, awaitStatusPoll, list, cancel, claim) where

import Control.Exception (throwIO)
import Control.Monad (when)
import Data.Maybe (fromMaybe)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (JobComplete)
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes (BusRequestCode (BusRequestTimeout))
import Xynolog.Errors (BusRequestError (..))
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Generated.Namespaces (JobNamespaceAnnounce, JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceConclude, JobNamespaceFail, JobNamespaceList, JobNamespacePollUntilComplete, JobNamespaceProgress, JobNamespaceQueued, JobNamespaceStatus)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.Worker qualified as Worker
import Prelude hiding (fail)

data JobNamespace = JobNamespace Bus.Bus EventBus Transport.Transport Bus.BusOptions Settings.ClientTiming

newJob :: Bus.Bus -> EventBus -> Transport.Transport -> Bus.BusOptions -> Settings.ClientTiming -> JobNamespace
newJob = JobNamespace

queued :: JobNamespace -> JobNamespaceQueued result
queued (JobNamespace _ bus _ _ _) = Local.events bus JobQueued NoScope

progress :: JobNamespace -> JobNamespaceProgress result
progress (JobNamespace _ bus _ _ _) = Local.events bus JobReportProgress NoScope

complete :: JobNamespace -> JobNamespaceComplete result
complete (JobNamespace _ bus _ _ _) = Local.events bus Channel.JobComplete NoScope

fail :: JobNamespace -> JobNamespaceFail result
fail (JobNamespace _ bus _ _ _) = Local.events bus JobFail NoScope

-- | The dispatcher's announcement of each end no worker reports: a
-- cancellation, or the conclusion of a job whose worker went silent.
conclude :: JobNamespace -> JobNamespaceConclude result
conclude (JobNamespace _ bus _ _ _) = Local.events bus JobConclude NoScope

-- | The dispatcher's announcement of each change of a job: the job as the
-- queue has it after the change, or the id of one the queue has let go of.
announce :: JobNamespace -> JobNamespaceAnnounce result
announce (JobNamespace _ bus _ _ _) = Local.events bus JobAnnounce NoScope

-- | The job as the queue holds it.
status :: JobNamespace -> JobNamespaceStatus
status namespace identity = statusWithin namespace identity Nothing

statusWithin :: JobNamespace -> JobId -> Maybe Integer -> IO Job
statusWithin (JobNamespace wire _ _ _ _) identity within =
  jobStatusResultResponse
    <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) within

-- | Asks at once, then every interval, and fails as timed out at the limit
-- from its first ask: an ask then in flight, or a wait, ends there. The job
-- as each ask finds it is given to the callback, where one is.
pollUntilComplete :: JobNamespace -> JobNamespacePollUntilComplete
pollUntilComplete namespace@(JobNamespace _ _ _ clock timing) identity options onStatus = do
  let interval = fromMaybe Timing.jobPollMs (options >>= jobPollOptionsEveryMs)
      limit = fromMaybe Timing.jobPollTimeoutMs (options >>= jobPollOptionsWithinMs)
  when (interval < 0 || limit < 0) (ioError (userError "negative job polling interval or timeout"))
  began <- Bus.requestNow clock
  let deadline = began + limit * 1000000
      loop = do
        now <- Bus.requestNow clock
        when (now >= deadline) (throwIO (BusRequestError BusRequestTimeout "job polling deadline expired" Nothing))
        value <- statusWithin namespace identity (Just (min (Settings.busRequestTimeoutMs timing) ((deadline - now + 999999) `div` 1000000)))
        mapM_ ($ value) onStatus
        if terminal value
          then pure value
          else do
            asked <- Bus.requestNow clock
            Bus.requestWaitUntil clock (min deadline (asked + interval * 1000000))
            loop
  loop
  where
    terminal (JobJobPending _) = False
    terminal (JobJobRunning _) = False
    terminal (JobJobComplete _) = True
    terminal (JobJobFailed _) = True
    terminal (JobJobCancelled _) = True

-- | Waits the client's own jobStatusPollMs, by its own clock.
awaitStatusPoll :: JobNamespace -> IO ()
awaitStatusPoll (JobNamespace _ _ _ clock timing) = do
  now <- Bus.requestNow clock
  Bus.requestWaitUntil clock (now + Settings.jobStatusPollMs timing * 1000000)

-- | One page of the jobs the queue has, the ended among them, oldest first:
-- the knowledge base's, or one resource's. A page begins at
-- 'jobListRequestAfter', the 'jobListResponseNext' of the page before, and
-- one with no 'jobListResponseNext' is the last.
list :: JobNamespace -> JobNamespaceList
list (JobNamespace wire _ _ _ _) page =
  jobListResultResponse <$> Bus.request wire JobListRequestedOperation page Nothing

cancel :: JobNamespace -> JobNamespaceCancel
cancel (JobNamespace wire _ _ _ _) identity =
  jobCancelResultCancelled . jobCancelResultBusEnvelopeResponse
    <$> Bus.request wire JobCancelRequestedOperation (JobCancelRequest {jobCancelRequestUserId = Nothing, jobCancelRequestJobId = identity}) Nothing

claim :: JobNamespace -> JobNamespaceClaim
claim (JobNamespace _ _ carrier clock timing) = Worker.newClaims carrier clock timing
