{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Job (JobNamespace, JobNamespaceQueued, JobNamespaceProgress, JobNamespaceComplete, JobNamespaceFail, JobNamespaceStatus, JobNamespacePollUntilComplete, JobNamespaceCancel, JobNamespaceClaim, newJob, queued, progress, complete, fail, status, pollUntilComplete, cancel, claim) where

import Control.Exception (throwIO)
import Control.Monad (when)
import Data.Maybe (fromMaybe)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (JobComplete)
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes (BusRequestCode (BusRequestTimeout))
import Xynolog.Errors (BusRequestError (..))
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Generated.Namespaces (JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceFail, JobNamespacePollUntilComplete, JobNamespaceProgress, JobNamespaceQueued, JobNamespaceStatus)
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

status :: JobNamespace -> JobNamespaceStatus
status namespace identity = statusWithin namespace identity Nothing

statusWithin :: JobNamespace -> JobId -> Maybe Integer -> IO JobStatusResponse
statusWithin (JobNamespace wire _ _ _ _) identity within =
  jobStatusResultResponse
    <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) within

-- | Asks at once, then every interval, and fails as timed out at the limit
-- from its first ask: an ask then in flight, or a wait, ends there. Each
-- status it is told is given to the callback, where one is.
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
        if terminal (jobStatusResponseStatus value)
          then pure value
          else do
            asked <- Bus.requestNow clock
            Bus.requestWaitUntil clock (min deadline (asked + interval * 1000000))
            loop
  loop
  where
    terminal JobStatusResponseStatusPending = False
    terminal JobStatusResponseStatusRunning = False
    terminal JobStatusResponseStatusComplete = True
    terminal JobStatusResponseStatusFailed = True
    terminal JobStatusResponseStatusCancelled = True

cancel :: JobNamespace -> JobNamespaceCancel
cancel (JobNamespace wire _ _ _ _) identity =
  jobCancelResultCancelled . jobCancelResultBusEnvelopeResponse
    <$> Bus.request wire JobCancelRequestedOperation (JobCancelRequest identity) Nothing

claim :: JobNamespace -> JobNamespaceClaim
claim (JobNamespace _ _ carrier clock timing) = Worker.newClaims carrier clock timing
