module Xynolog.Internal.DelegatedVerbs (mark, yield) where

import Xynolog.Internal.Delegation (Verb (..))
import Xynolog.Types

mark :: Verb MarkJobCompleteCommand
mark =
  Verb
    (\completion -> case completion of JobCompleteCommandMarkJobCompleteCommand value -> Just value; JobCompleteCommandYieldJobCompleteCommand _ -> Nothing)
    ( \job ->
        if jobMetadataType (jobCompleteMetadata job) /= JobTypeMark
          then Nothing
          else do
            result <- case jobCompleteResult job of
              -- A job completed without a result is stored with an empty one.
              JobStoredResultEmpty _ -> Just Nothing
              JobStoredResultJobResult value -> case value of
                JobResultMarkJobDone done -> Just (Just (MarkJobResultMarkJobDone done))
                JobResultYieldJobDone _ -> Nothing
                JobResultAnchoredTextJobDone _ -> Nothing
                JobResultJobDeclined decline -> Just (Just (MarkJobResultJobDeclined decline))
            pure (MarkJobCompleteCommand {markJobCompleteCommandUserId = Nothing, markJobCompleteCommandInstrument = Nothing, markJobCompleteCommandAttempt = Nothing, markJobCompleteCommandJobId = (jobMetadataId (jobCompleteMetadata job)), markJobCompleteCommandJobType = MarkJobCompleteCommandJobTypeMark, markJobCompleteCommandResourceId = (jobParamsResourceId (jobCompleteParams job)), markJobCompleteCommandResult = result})
    )

yield :: Verb YieldJobCompleteCommand
yield =
  Verb
    (\completion -> case completion of JobCompleteCommandMarkJobCompleteCommand _ -> Nothing; JobCompleteCommandYieldJobCompleteCommand value -> Just value)
    ( \job ->
        if jobMetadataType (jobCompleteMetadata job) /= JobTypeYield
          then Nothing
          else do
            result <- case jobCompleteResult job of
              -- A job completed without a result is stored with an empty one.
              JobStoredResultEmpty _ -> Just Nothing
              JobStoredResultJobResult value -> case value of
                JobResultMarkJobDone _ -> Nothing
                JobResultYieldJobDone done -> Just (Just (YieldJobResultYieldJobDone done))
                JobResultAnchoredTextJobDone done -> Just (Just (YieldJobResultAnchoredTextJobDone done))
                JobResultJobDeclined decline -> Just (Just (YieldJobResultJobDeclined decline))
            pure (YieldJobCompleteCommand {yieldJobCompleteCommandUserId = Nothing, yieldJobCompleteCommandInstrument = Nothing, yieldJobCompleteCommandAnnotationId = Nothing, yieldJobCompleteCommandAttempt = Nothing, yieldJobCompleteCommandJobId = (jobMetadataId (jobCompleteMetadata job)), yieldJobCompleteCommandJobType = YieldJobCompleteCommandJobTypeYield, yieldJobCompleteCommandResourceId = (jobParamsResourceId (jobCompleteParams job)), yieldJobCompleteCommandResult = result})
    )
