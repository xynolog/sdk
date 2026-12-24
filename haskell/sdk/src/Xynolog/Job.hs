{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Job (JobNamespace, JobNamespaceQueued, JobNamespaceProgress, JobNamespaceComplete, JobNamespaceFail, JobNamespaceConclude, JobNamespaceStatus, JobNamespacePollUntilComplete, JobNamespaceList, JobNamespaceCancel, JobNamespaceClaim, newJob, queued, progress, complete, fail, conclude, status, pollUntilComplete, list, cancel, claim) where

import Control.Exception (throwIO)
import Control.Monad (when)
import Data.Maybe (fromMaybe)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (JobComplete)
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes (BusRequestCode (BusRequestTimeout))
import Xynolog.Errors (BusRequestError (..))
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Generated.Namespaces (JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceConclude, JobNamespaceFail, JobNamespaceList, JobNamespacePollUntilComplete, JobNamespaceProgress, JobNamespaceQueued, JobNamespaceStatus)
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

-- | One page of the open jobs, those pending or running, oldest first: the
-- knowledge base's, or one resource's.
list :: JobNamespace -> JobNamespaceList
list (JobNamespace wire _ _ _ _) page =
  jobListResultResponse <$> Bus.request wire JobListRequestedOperation page Nothing

cancel :: JobNamespace -> JobNamespaceCancel
cancel (JobNamespace wire _ _ _ _) identity =
  jobCancelResultCancelled . jobCancelResultBusEnvelopeResponse
    <$> Bus.request wire JobCancelRequestedOperation (JobCancelRequest {jobCancelRequestUserId = Nothing, jobCancelRequestJobId = identity}) Nothing

claim :: JobNamespace -> JobNamespaceClaim
claim (JobNamespace _ _ carrier clock timing) = Worker.newClaims carrier clock timing
