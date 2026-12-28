-- | A worker's side of the job queue: 'Xynolog.Job.claim'.
--
-- A worker is any party that takes jobs and says how each one went. What it
-- promises the dispatcher, and everyone who follows a job, is
-- protocol/contract/WORKER-CONTRACT.md.
--
-- A program makes a 'Worker' for each of its loops, and gives it to
-- 'Xynolog.Job.claim' of the client it has. The client says which workers it
-- was given, and each then asks the queue for a job at every moment it becomes
-- idle, and never otherwise: when its client's list is answered, when the end
-- of its attempt is answered, and when an announcement wakes it.
--
-- An attempt ends once: by 'complete', 'fail' or 'release', and as failed when
-- the action 'next' handed the job to returns or throws before. An end is said
-- until it is answered, and the worker holds the job until then. The job in
-- hand is the worker's, not its client's: an end that was not answered before
-- the client closed is said by the next client the worker is given to, before
-- the worker claims.
--
-- 'commit', 'complete', 'fail' and 'release' each take last what that act was
-- done with. Its message states that and nothing an earlier call was given
-- (WORKER-CONTRACT L8). Every message of a job is sent in the job's trace (T1).
module Xynolog.Worker
  ( Worker,
    newWorker,
    workerId,
    accepts,
    engine,
    limits,
    setLimits,
    Claims,
    WorkerError (..),
    next,
    stalled,
    vitals,
    stop,
    HeldJob,
    SomeHeldJob (..),
    withHeldJob,
    module Xynolog.Internal.Generated.HeldJob,
    Description (..),
    description,
    trace,
    accepted,
    cancelled,
    settled,
    progress,
    checkpoint,
    commit,
    complete,
    fail,
    release,
  )
where

import Xynolog.Internal.Generated.HeldJob
import Xynolog.Internal.Worker.Claiming
import Xynolog.Internal.Worker.Held
import Xynolog.Internal.Worker.Own (Worker, accepts, engine, limits, newWorker, setLimits, workerId)
import Prelude ()
