{-# LANGUAGE OverloadedStrings #-}

-- | Generation, as state: whether a resource is being generated, the job, and
-- why it ended without a result.
--
-- A generation is under way from when it is asked for to when its job ends, a
-- wait to be tried again among it. What it made is in the job that is
-- complete, and how far it came in the one that is not.
module Xynolog.State.Yield (YieldStateUnit, newYieldStateUnit, isGenerating, job, failure, generate, dismissJob, dispose) where

import Control.Concurrent.STM
import Control.Exception (finally)
import Data.Text (Text)
import Data.Text qualified as Text
import Xynolog.Client qualified as Client
import Xynolog.Delegation qualified as Delegation
import Xynolog.Internal.Delegated qualified as Delegated
import Xynolog.Internal.StateTasks qualified as Tasks
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Types
import Xynolog.Yield qualified as Yield

data YieldStateUnit = YieldStateUnit Tasks.Tasks Client.Client Text (Delegated.Delegated Bool)

-- | The locale is the language a generation is written in when its request
-- states none: a BCP 47 tag.
newYieldStateUnit :: Client.Client -> Text -> IO YieldStateUnit
newYieldStateUnit client locale = do
  tasks <- Tasks.newTasks "yield state unit is closed"
  YieldStateUnit tasks client locale <$> atomically (Delegated.newDelegated False)

-- | Whether a generation is under way.
isGenerating :: YieldStateUnit -> State.StateValue Bool
isGenerating (YieldStateUnit _ _ _ delegated) = Delegated.underWay delegated

-- | The job asked for last, as the queue has it and then as it ended. None
-- before the queue has it, and once dismissed.
job :: YieldStateUnit -> State.StateValue (Maybe Job)
job (YieldStateUnit _ _ _ delegated) = Delegated.job delegated

-- | Why the last job ended without a result: it failed or was cancelled, or it
-- could be followed no further. None while one is under way, after one that
-- completed, and once dismissed.
failure :: YieldStateUnit -> State.StateValue (Maybe Delegation.DelegationFailure)
failure (YieldStateUnit _ _ _ delegated) = Delegated.failure delegated

-- | Generates a resource from a gathered context, as 'Yield.delegate' does, in
-- this unit's locale when the request states no language.
generate :: YieldStateUnit -> GenerationJobParams -> Maybe UserId -> IO ()
generate (YieldStateUnit tasks client locale delegated) params askedOf =
  Delegated.request tasks delegated True (Yield.delegate (Client.yield client) stated askedOf)
  where
    stated = case generationJobParamsLanguage params of
      Just language | not (Text.null language) -> params
      _ -> params {generationJobParamsLanguage = Just locale}

-- | Shows the last job no more, nor why it ended.
dismissJob :: YieldStateUnit -> STM ()
dismissJob (YieldStateUnit tasks _ _ delegated) = Delegated.dismiss tasks delegated

dispose :: YieldStateUnit -> IO ()
dispose (YieldStateUnit tasks _ _ delegated) = Tasks.dispose tasks `finally` atomically (Delegated.complete delegated)
