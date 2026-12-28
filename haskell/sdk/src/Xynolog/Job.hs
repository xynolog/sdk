-- | A job asked for, taken, ended and stopped; each as it is announced, its
-- status, and the queue's jobs; who works on them, and, for a worker, the
-- claiming of jobs. 'Xynolog.Mark.delegate' and 'Xynolog.Yield.delegate' ask
-- for a job and follow it.
module Xynolog.Job (JobNamespace, JobNamespaceAnnounce, JobNamespaceStatus, JobNamespaceList, JobNamespaceCreate, JobNamespaceTake, JobNamespaceComplete, JobNamespaceRelease, JobNamespaceCancel, JobNamespaceWorkers, JobNamespaceClaim, announce, status, list, create, take, complete, release, cancel, workers, claim) where

import Xynolog.Internal.Generated.Namespaces (JobNamespaceAnnounce, JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceCreate, JobNamespaceList, JobNamespaceRelease, JobNamespaceStatus, JobNamespaceTake, JobNamespaceWorkers)
import Xynolog.Internal.Job
import Prelude ()
