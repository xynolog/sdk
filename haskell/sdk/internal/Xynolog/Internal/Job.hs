{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Job (JobNamespace, newJob, queued, progress, complete, fail, conclude, announce, status, awaitAskAgain, list, cancel, claim) where

import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (JobComplete)
import Xynolog.Channels qualified as Channel
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Generated.Namespaces (JobNamespaceAnnounce, JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceConclude, JobNamespaceFail, JobNamespaceList, JobNamespaceProgress, JobNamespaceQueued, JobNamespaceStatus)
import Xynolog.Internal.Local qualified as Local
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
status (JobNamespace wire _ _ _ _) identity =
  jobStatusResultResponse <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) Nothing

-- | Waits the client's own jobAskAgainMs, by its own clock.
awaitAskAgain :: JobNamespace -> IO ()
awaitAskAgain (JobNamespace _ _ _ clock timing) = do
  now <- Bus.requestNow clock
  Bus.requestWaitUntil clock (now + Settings.jobAskAgainMs timing * 1000000)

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
