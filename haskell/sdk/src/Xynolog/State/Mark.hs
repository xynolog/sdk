{-# LANGUAGE OverloadedStrings #-}

-- | Marking, as one resource's state: the annotation being composed, and the
-- delegated job that is under way.
--
-- A selection ('Mark.request') becomes the annotation pending. Submitting it
-- ('Mark.submit') creates it, and it stops being pending when the knowledge
-- base says it is recorded; a creation that fails leaves it pending and says
-- so on the client's own bus. Both name the resource they are for, and a unit
-- acts only on its own.
--
-- The motivation a delegated job's parameters state is held until the job
-- ends. The job is held as the queue has it, from its creation, and stays once
-- it has ended, until it is dismissed or the next is asked for.
module Xynolog.State.Mark
  ( MarkStateUnit,
    newMarkStateUnit,
    pendingAnnotation,
    delegatingMotivation,
    job,
    failure,
    requestDelegate,
    cancelPending,
    dismissJob,
    dispose,
  )
where

import Control.Concurrent.STM
import Control.Exception (Handler (..), catches, finally)
import Control.Monad (unless, when)
import Data.Aeson (Value (..))
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Delegation qualified as Delegation
import Xynolog.Errors (BusRequestError (..), TransportError (..))
import Xynolog.Internal.Delegated qualified as Delegated
import Xynolog.Internal.Generated.MarkMotivation (markMotivation)
import Xynolog.Internal.Local qualified as Local
import Xynolog.Internal.StateTasks qualified as Tasks
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Mark qualified as Mark
import Xynolog.Types

data MarkStateUnit = MarkStateUnit Tasks.Tasks Client.Client ResourceId (State.StateValue (Maybe PendingAnnotation)) (Delegated.Delegated (Maybe Motivation))

newMarkStateUnit :: Client.Client -> ResourceId -> IO MarkStateUnit
newMarkStateUnit client resource = do
  tasks <- Tasks.newTasks "mark state unit is closed"
  unit <- atomically (MarkStateUnit tasks client resource <$> State.newStateValue Nothing <*> Delegated.newDelegated Nothing)
  Tasks.listen tasks (Client.bus client) [Channel.channelName Channel.MarkRequested, Channel.channelName Channel.MarkSubmit] $ \frame -> do
    let envelope = Transport.wireFrame frame
        payload = Object (busFramePayloadAdditionalProperties (busFramePayload envelope))
    if busFrameChannel envelope == Channel.channelName Channel.MarkRequested
      then case Channel.decodePayload Channel.MarkRequested payload of
        Left _ -> pure ()
        Right value ->
          when
            (markRequestedEventSource value == resource)
            ( atomically
                (State.update (pendingAnnotation unit) (Just (PendingAnnotation (markRequestedEventSelector value) (markRequestedEventMotivation value))))
            )
      else case Channel.decodePayload Channel.MarkSubmit payload of
        Left _ -> pure ()
        Right value -> when (markSubmitEventSource value == resource) (Tasks.fork tasks (create unit value))
  pure unit

-- | The annotation being composed, or none. Its selector is what
-- 'Mark.submit' takes.
pendingAnnotation :: MarkStateUnit -> State.StateValue (Maybe PendingAnnotation)
pendingAnnotation (MarkStateUnit _ _ _ pending _) = pending

-- | The motivation of the delegated job that is under way, or none.
delegatingMotivation :: MarkStateUnit -> State.StateValue (Maybe Motivation)
delegatingMotivation (MarkStateUnit _ _ _ _ delegated) = Delegated.underWay delegated

-- | The job asked for last, as the queue has it and then as it ended. None
-- before the queue has it, and once dismissed.
job :: MarkStateUnit -> State.StateValue (Maybe Job)
job (MarkStateUnit _ _ _ _ delegated) = Delegated.job delegated

-- | Why the last job ended without completing: it failed or was cancelled, or
-- it could be followed no further. None while one is under way, after one that
-- completed, and once dismissed.
failure :: MarkStateUnit -> State.StateValue (Maybe Delegation.DelegationFailure)
failure (MarkStateUnit _ _ _ _ delegated) = Delegated.failure delegated

create :: MarkStateUnit -> MarkSubmitEvent -> IO ()
create unit@(MarkStateUnit _ client resource _ _) submission = do
  let request =
        MarkAnnotationRequest
          { markAnnotationRequestMotivation = markSubmitEventMotivation submission,
            markAnnotationRequestTarget = AnnotationTarget {annotationTargetSelector = Just (markSubmitEventSelector submission), annotationTargetSource = resource, annotationTargetType = Nothing},
            markAnnotationRequestBody = markSubmitEventBody submission,
            markAnnotationRequestJobId = Nothing,
            markAnnotationRequestAttempt = Nothing
          }
      work = Mark.annotation (Client.mark client) request Nothing >> atomically (State.update (pendingAnnotation unit) Nothing)
      failed message = atomically (Local.signal (Client.bus client) Channel.MarkCreateError (ResourceErrorEvent {resourceErrorEventMessage = message, resourceErrorEventResourceId = resource}) Channel.NoScope)
  work `catches` [Handler (failed . busRequestErrorMessage), Handler (failed . transportErrorMessage)]

-- | Delegates the annotating of this unit's resource, as 'Mark.delegate' does.
requestDelegate :: MarkStateUnit -> MarkJobParams -> Maybe UserId -> IO ()
requestDelegate (MarkStateUnit tasks client resource _ delegated) params askedOf =
  Delegated.request tasks delegated (Just (markMotivation params)) (Mark.delegate (Client.mark client) resource params askedOf)

-- | Drops the annotation that is pending.
cancelPending :: MarkStateUnit -> STM ()
cancelPending unit@(MarkStateUnit tasks _ _ _ _) = Tasks.closed tasks >>= \over -> unless over (State.update (pendingAnnotation unit) Nothing)

-- | Shows the last job no more, nor why it ended.
dismissJob :: MarkStateUnit -> STM ()
dismissJob (MarkStateUnit tasks _ _ _ delegated) = Delegated.dismiss tasks delegated

dispose :: MarkStateUnit -> IO ()
dispose unit@(MarkStateUnit tasks _ _ _ delegated) =
  Tasks.dispose tasks `finally` atomically (State.complete (pendingAnnotation unit) >> Delegated.complete delegated)
