module Xynolog.Internal.Job (JobNamespace, newJob, announce, status, awaitAskAgain, list, create, take, complete, release, cancel, workers, claim) where

import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.EventBus (EventBus)
import Xynolog.Internal.Delegation (asking)
import Xynolog.Internal.Generated.Namespaces (JobNamespaceAnnounce, JobNamespaceCancel, JobNamespaceClaim, JobNamespaceComplete, JobNamespaceCreate, JobNamespaceList, JobNamespaceRelease, JobNamespaceStatus, JobNamespaceTake, JobNamespaceWorkers)
import Xynolog.Internal.JobDescription (metadataOf)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.Worker.Claiming (newClaims)
import Xynolog.Internal.Worker.Ending (released)
import Xynolog.Internal.Worker.Roster (Roster, rosterAgainMs, rosterClock)
import Xynolog.Types
import Prelude hiding (take)

-- | A job asked for, taken, ended and stopped. A job has somebody who asked
-- for it, and, while it runs, somebody who holds it. The queue alone says who
-- that is and how the job ended. So a call that comes too late is answered and
-- does not fail: 'jobReplyAccepted' says whether the queue did it, and
-- 'jobReplyJob' is the job as the queue has it.
data JobNamespace = JobNamespace Bus.Bus EventBus Roster

newJob :: Bus.Bus -> EventBus -> Roster -> JobNamespace
newJob = JobNamespace

-- | The dispatcher's announcement of each change of a job: the job as the
-- queue has it after the change, or the id of one the queue has let go of.
announce :: JobNamespace -> JobNamespaceAnnounce result
announce (JobNamespace _ bus _) = Local.events bus JobAnnounce NoScope

-- | The job as the queue holds it. A yield job's params are given without
-- their context.
status :: JobNamespace -> JobNamespaceStatus
status (JobNamespace wire _ _) identity =
  jobStatusResultResponse <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) Nothing

-- | Waits the client's own jobAskAgainMs, by its own clock.
awaitAskAgain :: JobNamespace -> IO ()
awaitAskAgain (JobNamespace _ _ roster) = do
  now <- Bus.requestNow (rosterClock roster)
  Bus.requestWaitUntil (rosterClock roster) (now + rosterAgainMs roster * 1000000)

-- | One page of the jobs the queue has, the ended among them, oldest first:
-- the knowledge base's, or one resource's. A page begins at
-- 'jobListRequestAfter', the 'jobListResponseNext' of the page before, and
-- one with no 'jobListResponseNext' is the last.
list :: JobNamespace -> JobNamespaceList
list (JobNamespace wire _ _) page =
  jobListResultResponse <$> Bus.request wire JobListRequestedOperation page Nothing

-- | Asks for a job, of one person alone where somebody is named, and follows
-- it no further: the job as the queue has it. Asked twice, two jobs are.
create :: JobNamespace -> JobNamespaceCreate
create (JobNamespace wire _ _) wanted askedOf = do
  command <- asking wanted askedOf
  jobCreatedResultResponse <$> Bus.request wire JobCreateOperation command Nothing

-- | Takes a job, as the caller saw it: they hold it from then on, when the
-- answer is that it was accepted, with the context a resource is made from and
-- what an earlier attempt made. Whoever holds a job already takes it again,
-- and is answered the same.
take :: JobNamespace -> JobNamespaceTake
take (JobNamespace wire _ _) job instrument =
  jobTakeResultResponse
    <$> Bus.request
      wire
      JobTakeOperation
      JobTakeCommand
        { jobTakeCommandUserId = Nothing,
          jobTakeCommandInstrument = instrument,
          jobTakeCommandJobId = jobMetadataId (metadataOf job),
          jobTakeCommandLastAttempt = lastAttempt job
        }
      Nothing

-- | The attempt of a job that is over last: 0 when none is. Whoever takes a
-- job says which they saw, so that one taken since is not taken twice. A job
-- that has ended says none, and is nobody's to take.
lastAttempt :: Job -> Integer
lastAttempt job = maybe 0 (jobAttemptValue . jobLastAttemptAttempt) $ case job of
  JobJobPending held -> jobPendingLastAttempt held
  JobJobRunning held -> jobRunningLastAttempt held
  JobJobComplete _ -> Nothing
  JobJobFailed _ -> Nothing
  JobJobCancelled _ -> Nothing

settle :: Bus.Bus -> JobSettleCommand -> IO JobReply
settle wire end = jobSettleResultResponse <$> Bus.request wire JobSettleOperation end Nothing

-- | Says that a job the caller holds is done, with its result where there is
-- one to give.
complete :: JobNamespace -> JobNamespaceComplete
complete (JobNamespace wire _ _) job result instrument =
  settle wire $
    JobSettleCommandCompletedJobSettleCommand
      CompletedJobSettleCommand
        { completedJobSettleCommandUserId = Nothing,
          completedJobSettleCommandInstrument = instrument,
          completedJobSettleCommandJobId = jobMetadataId (jobRunningMetadata job),
          completedJobSettleCommandAttempt = jobRunningAttempt job,
          completedJobSettleCommandOutcome = CompletedJobSettleCommandOutcomeCompleted,
          completedJobSettleCommandResult = result
        }

-- | Gives back a job the caller holds, for somebody else to take, and says how
-- far they came. It counts as no failure.
release :: JobNamespace -> JobNamespaceRelease
release (JobNamespace wire _ _) job reached instrument =
  settle wire $
    JobSettleCommandReleasedJobSettleCommand
      (released (jobMetadataId (jobRunningMetadata job)) (jobRunningAttempt job))
        { releasedJobSettleCommandInstrument = instrument,
          releasedJobSettleCommandCompletedUnits = reached >>= jobReachedCompletedUnits,
          releasedJobSettleCommandUnitCursors = reached >>= jobReachedUnitCursors
        }

-- | Asks for a job to be stopped. One nobody holds is cancelled at once; of
-- one that runs its holder is told, who ends it.
cancel :: JobNamespace -> JobNamespaceCancel
cancel (JobNamespace wire _ _) identity instrument =
  jobCancelResultResponse
    <$> Bus.request wire JobCancelRequestedOperation (JobCancelRequest {jobCancelRequestUserId = Nothing, jobCancelRequestInstrument = instrument, jobCancelRequestJobId = identity}) Nothing

-- | Who takes jobs here, by account: the workers each said last that it runs,
-- what each takes and with which engine, and when that was said. It does not
-- say that they are there now.
workers :: JobNamespace -> JobNamespaceWorkers
workers (JobNamespace wire _ _) =
  jobWorkersResultResponseAccounts . jobWorkersResultResponse
    <$> Bus.request wire JobWorkersRequestedOperation JobWorkersRequest Nothing

-- | A worker's side: claims the jobs the worker accepts, and holds one at a
-- time ('Xynolog.Worker.next'). The transport's stream must name
-- 'Xynolog.Claims.jobClaimChannels', and 'Xynolog.Claims.jobCommitChannels'
-- for a worker that commits. The worker is the caller's: given to another
-- client's claims later, it brings the job it holds.
claim :: JobNamespace -> JobNamespaceClaim
claim (JobNamespace _ _ roster) = newClaims roster
