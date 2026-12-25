-- | Jobs: their lifecycle as it is announced, their status, the list of those
-- the queue has, their cancellation, and, for a worker, the claiming of them.
module Xynolog.Job (JobNamespace, JobNamespaceQueued, JobNamespaceProgress, JobNamespaceComplete, JobNamespaceFail, JobNamespaceConclude, JobNamespaceAnnounce, JobNamespaceStatus, JobNamespacePollUntilComplete, JobNamespaceList, JobNamespaceCancel, JobNamespaceClaim, newJob, queued, progress, complete, fail, conclude, announce, status, pollUntilComplete, list, cancel, claim) where

import Xynolog.Internal.Generated.Namespaces (JobNamespaceAnnounce, JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceConclude, JobNamespaceFail, JobNamespaceList, JobNamespacePollUntilComplete, JobNamespaceProgress, JobNamespaceQueued, JobNamespaceStatus)
import Xynolog.Internal.Job
import Prelude ()
